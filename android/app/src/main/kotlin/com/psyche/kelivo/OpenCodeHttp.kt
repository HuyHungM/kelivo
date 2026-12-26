package com.psyche.kelivo

import android.os.Build
import android.util.Base64
import java.io.BufferedInputStream
import java.io.BufferedOutputStream
import java.io.ByteArrayOutputStream
import java.io.EOFException
import java.io.IOException
import java.io.InputStream
import java.net.Inet6Address
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.Socket
import java.net.SocketTimeoutException
import java.util.Locale
import java.util.zip.GZIPInputStream
import java.util.zip.InflaterInputStream
import java.util.zip.ZipException
import javax.net.ssl.SSLException
import javax.net.ssl.SSLSocket
import javax.net.ssl.SSLSocketFactory

internal const val MAX_BODY_CHUNK = 16 * 1024
private const val OPENCODE_HOST = "opencode.ai"
private const val OPENCODE_PORT = 443
private const val MAX_RESPONSE_HEAD_LINE = 8 * 1024
private const val MAX_RESPONSE_HEAD_BYTES = 64 * 1024
private const val MAX_CHUNK_LINE = 8 * 1024
private const val MAX_HEX_CHUNK_DIGITS = 16

internal val OPENCODE_REQUIRED_CIPHER_SUITES = listOf(
    "TLS_AES_128_GCM_SHA256",
    "TLS_AES_256_GCM_SHA384",
    "TLS_CHACHA20_POLY1305_SHA256",
    "TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256",
    "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256",
    "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384",
    "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384",
    "TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256",
    "TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256",
    "TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA",
    "TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA",
    "TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA",
    "TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA",
    "TLS_RSA_WITH_AES_128_GCM_SHA256",
    "TLS_RSA_WITH_AES_256_GCM_SHA384",
    "TLS_RSA_WITH_AES_128_CBC_SHA",
    "TLS_RSA_WITH_AES_256_CBC_SHA",
)

internal class OpenCodeValidationException(
    val code: String,
    message: String,
) : Exception(message)

internal class HttpFailure(
    val code: String,
    message: String,
) : Exception(message)

internal class CancelledException : Exception()

private val FORBIDDEN_REQUEST_HEADERS = setOf(
    "host",
    "connection",
    "transfer-encoding",
    "proxy-authorization",
    "proxy-connection",
    "keep-alive",
    "te",
    "trailer",
    "upgrade",
)

private val PROXY_TYPES = setOf("http", "https", "socks5")

internal fun validateOpenCodeRequest(
    uri: java.net.URI,
    method: String,
    headers: Map<String, String>,
    bodySize: Int,
    proxy: OpenCodeProxy?,
    timeoutMs: Int,
) {
    if (uri.scheme != "https" ||
        uri.host != OPENCODE_HOST ||
        (uri.port != -1 && uri.port != OPENCODE_PORT) ||
        uri.rawUserInfo != null ||
        uri.rawFragment != null ||
        uri.rawQuery != null
    ) {
        throw OpenCodeValidationException("invalid_url", "Request URL must be the official OpenCode HTTPS origin")
    }
    if (method != "GET" && method != "POST") {
        throw OpenCodeValidationException("invalid_method", "Unsupported OpenCode request method")
    }
    val path = uri.rawPath
    if ((method == "GET" && path != "/inference/v1/models") ||
        (method == "POST" && path != "/inference/v1/chat/completions")
    ) {
        throw OpenCodeValidationException("invalid_endpoint", "Unsupported OpenCode endpoint")
    }
    if (timeoutMs < 0) {
        throw OpenCodeValidationException("invalid_timeout", "timeoutMs must be non-negative")
    }
    if (bodySize < 0) {
        throw OpenCodeValidationException("invalid_request", "Request body size is invalid")
    }

    val seen = HashSet<String>()
    for ((name, value) in headers) {
        if (!isHttpToken(name) || !isRequestHeaderValue(value)) {
            throw OpenCodeValidationException("invalid_header", "Request header is malformed")
        }
        val lower = name.lowercase(Locale.ROOT)
        if (!seen.add(lower)) {
            throw OpenCodeValidationException("invalid_header", "Duplicate request header")
        }
        if (lower in FORBIDDEN_REQUEST_HEADERS) {
            throw OpenCodeValidationException("invalid_header", "Request header is owned by the transport")
        }
        if (lower == "content-length") {
            if (!isAsciiDigits(value) || value.toLongOrNull() != bodySize.toLong()) {
                throw OpenCodeValidationException("invalid_header", "Request content-length does not match the body")
            }
        }
    }

    if (proxy != null) {
        validateOpenCodeProxy(proxy)
    }
}

internal fun validateOpenCodeProxy(proxy: OpenCodeProxy) {
    if (proxy.type !in PROXY_TYPES) {
        throw OpenCodeValidationException("invalid_proxy", "Unsupported proxy type")
    }
    if (!isValidProxyHost(proxy.host)) {
        throw OpenCodeValidationException("invalid_proxy", "Invalid proxy host")
    }
    if (proxy.port !in 1..65535) {
        throw OpenCodeValidationException("invalid_proxy", "Invalid proxy port")
    }
    validateProxyCredential(proxy.username)
    validateProxyCredential(proxy.password)
    if (proxy.type == "socks5") {
        if ((proxy.username == null) != (proxy.password == null)) {
            throw OpenCodeValidationException("invalid_proxy", "SOCKS5 credentials must be provided together")
        }
        for (credential in listOfNotNull(proxy.username, proxy.password)) {
            val length = credential.toByteArray(Charsets.UTF_8).size
            if (length !in 1..255) {
                throw OpenCodeValidationException("invalid_proxy", "SOCKS5 credentials are out of range")
            }
        }
    }
}

private fun validateProxyCredential(value: String?) {
    if (value == null) return
    if (value.any { Character.isISOControl(it) }) {
        throw OpenCodeValidationException("invalid_proxy", "Proxy credentials contain control characters")
    }
}

private fun isValidProxyHost(host: String): Boolean {
    if (host.isEmpty() || host.any { it.isWhitespace() || Character.isISOControl(it) }) return false
    if (host.any { it in "/\\?#@%,[]" }) return false
    if (host.contains(':')) {
        return try {
            InetAddress.getByName(host) is Inet6Address
        } catch (_: Exception) {
            false
        }
    }
    if (host.length > 253 || host.startsWith('.') || host.endsWith('.')) return false
    return host.split('.').all { label ->
        label.length in 1..63 &&
            label.first().isLetterOrDigit() &&
            label.last().isLetterOrDigit() &&
            label.all { it.isLetterOrDigit() || it == '-' } &&
            label.all { it.code < 128 }
    }
}

private fun isHttpToken(value: String): Boolean {
    if (value.isEmpty()) return false
    return value.all { ch ->
        ch in '0'..'9' ||
            ch in 'A'..'Z' ||
            ch in 'a'..'z' ||
            ch in "!#$%&'*+-.^_`|~"
    }
}

private fun isRequestHeaderValue(value: String): Boolean =
    value.all { it == '\t' || it.code in 0x20..0x7E }

private fun isResponseHeaderValue(value: String): Boolean =
    value.all { it == '\t' || it.code in 0x20..0x7E }

private fun isAsciiDigits(value: String): Boolean =
    value.isNotEmpty() && value.all { it in '0'..'9' }

internal fun executeOpenCodeRequest(
    request: OpenCodeRequest,
    call: OpenCodeCall,
    socketFactory: () -> Socket = { Socket() },
    tlsFactory: SSLSocketFactory = SSLSocketFactory.getDefault() as SSLSocketFactory,
) {
    try {
        validateOpenCodeRequest(
            request.uri,
            request.method,
            request.headers,
            request.body.size,
            request.proxy,
            request.timeoutMs,
        )
    } catch (error: OpenCodeValidationException) {
        call.fail(error.code, error.message ?: "Invalid request")
        return
    }
    if (call.isCancelled) return

    var rawSocket: Socket? = null
    var tlsSocket: SSLSocket? = null
    try {
        val raw = socketFactory()
        rawSocket = raw
        call.own(raw)
        if (call.isCancelled) throw CancelledException()

        raw.soTimeout = request.timeoutMs
        val target = request.proxy?.let { InetSocketAddress(it.host, it.port) }
            ?: InetSocketAddress(OPENCODE_HOST, OPENCODE_PORT)
        if (request.timeoutMs > 0) {
            raw.connect(target, request.timeoutMs)
        } else {
            raw.connect(target)
        }
        if (call.isCancelled) throw CancelledException()

        val tunnel = request.proxy?.let {
            establishProxyTunnel(raw, it, call, tlsFactory, request.timeoutMs)
        } ?: raw
        if (call.isCancelled) throw CancelledException()

        val created = tlsFactory.createSocket(tunnel, OPENCODE_HOST, OPENCODE_PORT, true)
        val tls = created as? SSLSocket
            ?: throw HttpFailure("tls_failed", "TLS factory did not create an SSLSocket")
        tlsSocket = tls
        tls.soTimeout = request.timeoutMs
        configureTls(tls)
        if (call.isCancelled) throw CancelledException()
        tls.startHandshake()
        if (call.isCancelled) throw CancelledException()

        writeRequest(tls, request)
        executeResponse(tls, call)
    } catch (_: CancelledException) {
        // Cancellation wins and emits no terminal event.
    } catch (error: HttpFailure) {
        if (!call.isCancelled) call.fail(error.code, error.message ?: error.code)
    } catch (error: Exception) {
        if (!call.isCancelled) {
            val (code, message) = mapFailure(error)
            call.fail(code, message)
        }
    } finally {
        val tls = tlsSocket
        if (tls != null) {
            runCatching { tls.close() }
        } else {
            val raw = rawSocket
            if (raw != null && !call.isCancelled) {
                runCatching { raw.close() }
            }
        }
    }
}

private fun establishProxyTunnel(
    raw: Socket,
    proxy: OpenCodeProxy,
    call: OpenCodeCall,
    tlsFactory: SSLSocketFactory,
    timeoutMs: Int,
): Socket = when (proxy.type) {
    "http" -> {
        connectHttpTunnel(raw, proxy, call)
        raw
    }
    "https" -> {
        val proxyTls = (tlsFactory.createSocket(raw, proxy.host, proxy.port, true) as? SSLSocket)
            ?: throw HttpFailure("tls_failed", "TLS factory did not create an SSLSocket")
        call.own(proxyTls)
        proxyTls.soTimeout = timeoutMs
        configureTls(proxyTls)
        if (call.isCancelled) throw CancelledException()
        proxyTls.startHandshake()
        if (call.isCancelled) throw CancelledException()
        connectHttpTunnel(proxyTls, proxy, call)
        proxyTls
    }
    "socks5" -> {
        connectSocks5Tunnel(raw, proxy, call)
        raw
    }
    else -> throw HttpFailure("invalid_proxy", "Unsupported proxy type")
}

private fun connectHttpTunnel(socket: Socket, proxy: OpenCodeProxy, call: OpenCodeCall) {
    val output = socket.getOutputStream()
    val connect = buildString {
        append("CONNECT ").append(OPENCODE_HOST).append(':').append(OPENCODE_PORT).append(" HTTP/1.1\r\n")
        append("Host: ").append(OPENCODE_HOST).append(':').append(OPENCODE_PORT).append("\r\n")
        if (proxy.username != null || proxy.password != null) {
            val credentials = "${proxy.username.orEmpty()}:${proxy.password.orEmpty()}"
            val token = Base64.encodeToString(credentials.toByteArray(Charsets.UTF_8), Base64.NO_WRAP)
            append("Proxy-Authorization: Basic ").append(token).append("\r\n")
        }
        append("\r\n")
    }
    output.write(connect.toByteArray(Charsets.ISO_8859_1))
    output.flush()
    if (call.isCancelled) throw CancelledException()
    val status = readProxyStatus(socket.getInputStream())
    if (call.isCancelled) throw CancelledException()
    if (status == 407) throw HttpFailure("proxy_auth_failed", "Proxy authentication failed")
    if (status != 200) {
        throw HttpFailure("proxy_connect_failed", "Proxy tunnel request was rejected with status $status")
    }
}

private fun readProxyStatus(input: InputStream): Int {
    var totalBytes = 0
    return try {
        val statusLine = readHeadLine(input)
        totalBytes += statusLine.length + 2
        val (status, _) = parseStatusLine(statusLine)
        while (true) {
            val line = readHeadLine(input)
            totalBytes += line.length + 2
            if (totalBytes > MAX_RESPONSE_HEAD_BYTES) {
                throw HttpFailure("malformed_response", "Proxy response headers are too large")
            }
            if (line.isEmpty()) break
        }
        status
    } catch (error: HttpFailure) {
        throw HttpFailure("proxy_handshake_failed", error.message ?: "Malformed proxy response")
    }
}

private fun connectSocks5Tunnel(socket: Socket, proxy: OpenCodeProxy, call: OpenCodeCall) {
    val input = socket.getInputStream()
    val output = socket.getOutputStream()
    val hasCredentials = proxy.username != null || proxy.password != null
    val methods = if (hasCredentials) byteArrayOf(0x00, 0x02) else byteArrayOf(0x00)
    output.write(byteArrayOf(0x05, methods.size.toByte()) + methods)
    output.flush()
    if (call.isCancelled) throw CancelledException()

    val greeting = readProxyBytes(input, 2)
    if ((greeting[0].toInt() and 0xFF) != 5) {
        throw HttpFailure("proxy_handshake_failed", "Malformed SOCKS5 proxy response")
    }
    when (val method = greeting[1].toInt() and 0xFF) {
        0x00 -> Unit
        0x02 -> {
            if (!hasCredentials) {
                throw HttpFailure("proxy_auth_failed", "SOCKS5 proxy requires authentication")
            }
            val username = (proxy.username ?: "").toByteArray(Charsets.UTF_8)
            val password = (proxy.password ?: "").toByteArray(Charsets.UTF_8)
            val auth = ByteArray(3 + username.size + password.size)
            auth[0] = 0x01
            auth[1] = username.size.toByte()
            System.arraycopy(username, 0, auth, 2, username.size)
            auth[2 + username.size] = password.size.toByte()
            System.arraycopy(password, 0, auth, 3 + username.size, password.size)
            output.write(auth)
            output.flush()
            if (call.isCancelled) throw CancelledException()
            val authReply = readProxyBytes(input, 2)
            if ((authReply[0].toInt() and 0xFF) != 1) {
                throw HttpFailure("proxy_handshake_failed", "Malformed SOCKS5 authentication response")
            }
            if ((authReply[1].toInt() and 0xFF) != 0) {
                throw HttpFailure("proxy_auth_failed", "SOCKS5 proxy authentication failed")
            }
        }
        0xFF -> throw HttpFailure("proxy_auth_failed", "SOCKS5 proxy rejected all authentication methods")
        else -> throw HttpFailure("proxy_handshake_failed", "SOCKS5 proxy selected an unsupported authentication method")
    }

    val hostBytes = OPENCODE_HOST.toByteArray(Charsets.US_ASCII)
    val connect = ByteArray(7 + hostBytes.size)
    connect[0] = 0x05
    connect[1] = 0x01
    connect[2] = 0x00
    connect[3] = 0x03
    connect[4] = hostBytes.size.toByte()
    System.arraycopy(hostBytes, 0, connect, 5, hostBytes.size)
    connect[5 + hostBytes.size] = (OPENCODE_PORT shr 8).toByte()
    connect[6 + hostBytes.size] = OPENCODE_PORT.toByte()
    output.write(connect)
    output.flush()
    if (call.isCancelled) throw CancelledException()

    val replyHead = readProxyBytes(input, 4)
    if ((replyHead[0].toInt() and 0xFF) != 5) {
        throw HttpFailure("proxy_handshake_failed", "Malformed SOCKS5 connect response")
    }
    val replyCode = replyHead[1].toInt() and 0xFF
    if ((replyHead[2].toInt() and 0xFF) != 0) {
        throw HttpFailure("proxy_handshake_failed", "Malformed SOCKS5 connect response")
    }
    val addressLength = when (replyHead[3].toInt() and 0xFF) {
        0x01 -> 4
        0x04 -> 16
        0x03 -> readProxyBytes(input, 1)[0].toInt() and 0xFF
        else -> throw HttpFailure("proxy_handshake_failed", "Malformed SOCKS5 proxy address type")
    }
    if (addressLength > 0) readProxyBytes(input, addressLength)
    readProxyBytes(input, 2)
    if (call.isCancelled) throw CancelledException()
    if (replyCode != 0) {
        throw HttpFailure("proxy_connect_failed", "SOCKS5 proxy connect failed with code $replyCode")
    }
}

private fun readProxyBytes(input: InputStream, count: Int): ByteArray {
    if (count == 0) return ByteArray(0)
    val bytes = ByteArray(count)
    var offset = 0
    while (offset < count) {
        val read = try {
            input.read(bytes, offset, count - offset)
        } catch (error: SocketTimeoutException) {
            throw error
        } catch (_: IOException) {
            throw HttpFailure("proxy_handshake_failed", "Proxy handshake was interrupted")
        }
        if (read < 0) throw HttpFailure("proxy_handshake_failed", "Truncated proxy handshake")
        offset += read
    }
    return bytes
}

private fun configureTls(socket: SSLSocket) {
    val supportedCiphers = try {
        socket.supportedCipherSuites.toSet()
    } catch (_: Exception) {
        throw HttpFailure("tls_unsupported", "Platform TLS cipher support is unavailable")
    }
    if (OPENCODE_REQUIRED_CIPHER_SUITES.any { it !in supportedCiphers }) {
        throw HttpFailure("tls_unsupported", "Required TLS cipher suites are not supported by this platform")
    }
    val supportedProtocols = try {
        socket.supportedProtocols.toSet()
    } catch (_: Exception) {
        throw HttpFailure("tls_unsupported", "Platform TLS protocol support is unavailable")
    }
    if ("TLSv1.3" !in supportedProtocols || "TLSv1.2" !in supportedProtocols) {
        throw HttpFailure("tls_unsupported", "Required secure TLS protocols are not supported by this platform")
    }
    try {
        socket.useClientMode = true
        socket.enabledProtocols = arrayOf("TLSv1.3", "TLSv1.2")
        socket.enabledCipherSuites = OPENCODE_REQUIRED_CIPHER_SUITES.toTypedArray()
        val parameters = socket.sslParameters
        parameters.endpointIdentificationAlgorithm = "HTTPS"
        if (Build.VERSION.SDK_INT >= 29) {
            try {
                parameters.applicationProtocols = arrayOf("http/1.1")
            } catch (_: UnsupportedOperationException) {
                // ALPN is optional on providers that do not expose it.
            }
        }
        socket.sslParameters = parameters
    } catch (_: Exception) {
        throw HttpFailure("tls_unsupported", "Required TLS configuration is not supported by this platform")
    }
}

private fun writeRequest(socket: SSLSocket, request: OpenCodeRequest) {
    val output = BufferedOutputStream(socket.outputStream)
    val head = buildString {
        append(request.method).append(' ').append(request.uri.rawPath).append(" HTTP/1.1\r\n")
        append("Host: ").append(OPENCODE_HOST).append("\r\n")
        append("Connection: close\r\n")
        append("Content-Length: ").append(request.body.size).append("\r\n")
        for ((name, value) in request.headers) {
            if (name.equals("content-length", ignoreCase = true)) continue
            append(name).append(": ").append(value).append("\r\n")
        }
        append("\r\n")
    }
    output.write(head.toByteArray(Charsets.ISO_8859_1))
    if (request.body.isNotEmpty()) output.write(request.body)
    output.flush()
}

private data class ResponseHead(
    val statusCode: Int,
    val reasonPhrase: String?,
    val headers: Map<String, String>,
    val contentLength: Long?,
)

private enum class FramingKind { EMPTY, CONTENT_LENGTH, CHUNKED, CLOSE }

private data class ResponseFraming(
    val kind: FramingKind,
    val contentLength: Long,
    val exposedLength: Long?,
    val encoding: ResponseEncoding,
)

private enum class ResponseEncoding { IDENTITY, GZIP, DEFLATE, UNSUPPORTED }

private fun executeResponse(socket: SSLSocket, call: OpenCodeCall) {
    val input = BufferedInputStream(socket.inputStream)
    val head = readResponseHead(input)
    val framing = determineFraming(head)

    if (call.isCancelled) throw CancelledException()
    call.emitHeaders(
        head.statusCode,
        head.reasonPhrase,
        head.headers,
        framing.exposedLength,
    )
    if (call.isCancelled) throw CancelledException()

    if (framing.kind == FramingKind.EMPTY) {
        if (!call.isCancelled) call.complete()
        return
    }
    if (framing.encoding == ResponseEncoding.UNSUPPORTED) {
        throw HttpFailure("unsupported_encoding", "Response content encoding is not supported")
    }

    val source: InputStream = when (framing.kind) {
        FramingKind.CONTENT_LENGTH -> ContentLengthInputStream(input, framing.contentLength)
        FramingKind.CHUNKED -> ChunkedInputStream(input)
        FramingKind.CLOSE -> input
        FramingKind.EMPTY -> error("empty body handled above")
    }
    val body: InputStream = try {
        when (framing.encoding) {
            ResponseEncoding.IDENTITY -> source
            ResponseEncoding.GZIP -> GZIPInputStream(source)
            ResponseEncoding.DEFLATE -> InflaterInputStream(source)
            ResponseEncoding.UNSUPPORTED -> error("unsupported encoding handled above")
        }
    } catch (error: EOFException) {
        throw HttpFailure("truncated_body", "Compressed response body is truncated")
    } catch (error: ZipException) {
        throw HttpFailure("decode_failed", "Compressed response body could not be decoded")
    }

    val buffer = ByteArray(MAX_BODY_CHUNK)
    try {
        while (true) {
            if (call.isCancelled) throw CancelledException()
            val count = body.read(buffer)
            if (count < 0) break
            if (count == 0) continue
            val chunk = if (count == buffer.size) buffer.copyOf() else buffer.copyOf(count)
            call.emitBody(chunk)
            if (call.isCancelled) throw CancelledException()
        }
    } catch (error: ZipException) {
        throw HttpFailure("decode_failed", "Compressed response body could not be decoded")
    } catch (error: EOFException) {
        throw HttpFailure("truncated_body", "Response body is truncated")
    }
    if (call.isCancelled) throw CancelledException()
    call.complete()
}

private fun readResponseHead(input: InputStream): ResponseHead {
    while (true) {
        val statusLine = try {
            readHeadLine(input)
        } catch (error: HttpFailure) {
            throw HttpFailure("malformed_response", error.message ?: "Malformed response")
        }
        val (statusCode, reasonPhrase) = parseStatusLine(statusLine)
        val headerLines = ArrayList<String>()
        var totalBytes = statusLine.length + 2
        while (true) {
            val line = try {
                readHeadLine(input)
            } catch (error: HttpFailure) {
                throw HttpFailure("malformed_response", error.message ?: "Malformed response")
            }
            totalBytes += line.length + 2
            if (totalBytes > MAX_RESPONSE_HEAD_BYTES) {
                throw HttpFailure("malformed_response", "Response headers are too large")
            }
            if (line.isEmpty()) break
            headerLines += line
        }
        if (statusCode == 100) continue
        if (statusCode in 101..199) {
            throw HttpFailure("malformed_response", "Unsupported interim response")
        }

        val headers = LinkedHashMap<String, String>()
        val lowerToName = HashMap<String, String>()
        val contentLengths = ArrayList<String>()
        val transferEncodings = ArrayList<String>()
        for (line in headerLines) {
            if (line[0] == ' ' || line[0] == '\t') {
                throw HttpFailure("malformed_response", "Folded response headers are not accepted")
            }
            val colon = line.indexOf(':')
            if (colon <= 0) throw HttpFailure("malformed_response", "Malformed response header")
            val name = line.substring(0, colon)
            if (!isHttpToken(name)) throw HttpFailure("malformed_response", "Malformed response header name")
            val value = line.substring(colon + 1).trim { it == ' ' || it == '\t' }
            if (!isResponseHeaderValue(value)) {
                throw HttpFailure("malformed_response", "Malformed response header value")
            }
            val lower = name.lowercase(Locale.ROOT)
            if (lower == "content-length") contentLengths += value
            if (lower == "transfer-encoding") transferEncodings += value
            val existingName = lowerToName[lower]
            if (existingName == null) {
                lowerToName[lower] = name
                headers[name] = value
            } else if (lower != "content-length") {
                headers[existingName] = headers[existingName] + ", " + value
                if (lower == "transfer-encoding") {
                    transferEncodings[transferEncodings.size - 1] = value
                }
            }
        }
        return ResponseHead(
            statusCode = statusCode,
            reasonPhrase = reasonPhrase,
            headers = headers,
            contentLength = resolveContentLength(contentLengths, transferEncodings),
        )
    }
}

private fun parseStatusLine(line: String): Pair<Int, String?> {
    val prefix = when {
        line.startsWith("HTTP/1.1 ") -> "HTTP/1.1 "
        line.startsWith("HTTP/1.0 ") -> "HTTP/1.0 "
        else -> throw HttpFailure("malformed_response", "Malformed response status line")
    }
    val rest = line.substring(prefix.length)
    if (rest.length < 3) throw HttpFailure("malformed_response", "Malformed response status code")
    val codeText = rest.substring(0, 3)
    if (!isAsciiDigits(codeText)) throw HttpFailure("malformed_response", "Malformed response status code")
    if (rest.length > 3 && rest[3] != ' ') {
        throw HttpFailure("malformed_response", "Malformed response status line")
    }
    val status = codeText.toInt()
    if (status !in 100..999) throw HttpFailure("malformed_response", "Malformed response status code")
    val reason = if (rest.length > 4) rest.substring(4) else null
    if (reason != null && !isResponseHeaderValue(reason)) {
        throw HttpFailure("malformed_response", "Malformed response reason phrase")
    }
    return status to reason
}

private fun readHeadLine(input: InputStream): String {
    val out = ByteArrayOutputStream()
    while (true) {
        val value = input.read()
        if (value < 0) throw HttpFailure("malformed_response", "Truncated response head")
        if (value == '\n'.code) {
            val bytes = out.toByteArray()
            if (bytes.isEmpty() || bytes[bytes.size - 1] != '\r'.code.toByte()) {
                throw HttpFailure("malformed_response", "Response line is missing CRLF")
            }
            return String(bytes, 0, bytes.size - 1, Charsets.ISO_8859_1)
        }
        out.write(value)
        if (out.size() > MAX_RESPONSE_HEAD_LINE) {
            throw HttpFailure("malformed_response", "Response header line is too large")
        }
    }
}

/**
 * Resolves Content-Length / Transfer-Encoding framing before headers are
 * emitted and verifies that duplicate transfer headers do not change values.
 */
private fun resolveContentLength(
    contentLengths: List<String>,
    transferEncodings: List<String>,
): Long? {
    var parsedLength: Long? = null
    for (raw in contentLengths) {
        if (!isAsciiDigits(raw)) {
            throw HttpFailure("invalid_content_length", "Response Content-Length is invalid")
        }
        val length = raw.toLongOrNull()
            ?: throw HttpFailure("invalid_content_length", "Response Content-Length is out of range")
        if (parsedLength == null) {
            parsedLength = length
        } else if (parsedLength != length) {
            throw HttpFailure("content_length_conflict", "Response Content-Length values conflict")
        }
    }
    if (transferEncodings.isNotEmpty()) {
        if (parsedLength != null) {
            throw HttpFailure("framing_conflict", "Response has both Content-Length and Transfer-Encoding")
        }
        val tokens = transferEncodings
            .flatMap { it.split(',') }
            .map { it.trim().lowercase(Locale.ROOT) }
            .filter { it.isNotEmpty() }
        if (tokens != listOf("chunked")) {
            throw HttpFailure("unsupported_framing", "Response transfer encoding is not supported")
        }
    }
    return parsedLength
}

private fun determineFraming(head: ResponseHead): ResponseFraming {
    val rawEncoding = head.headers.entries
        .firstOrNull { it.key.equals("Content-Encoding", ignoreCase = true) }
        ?.value
        ?.trim()
        ?.lowercase(Locale.ROOT)
    val hasTransferEncoding = head.headers.keys.any { it.equals("Transfer-Encoding", ignoreCase = true) }
    val encoding = when (rawEncoding) {
        null, "", "identity" -> ResponseEncoding.IDENTITY
        "gzip", "x-gzip" -> ResponseEncoding.GZIP
        "deflate" -> ResponseEncoding.DEFLATE
        else -> ResponseEncoding.UNSUPPORTED
    }
    val transformsLength = rawEncoding != null && rawEncoding != "identity"

    if (head.statusCode == 204 || head.statusCode == 304) {
        return ResponseFraming(FramingKind.EMPTY, 0, 0, ResponseEncoding.IDENTITY)
    }

    if (hasTransferEncoding) {
        return ResponseFraming(FramingKind.CHUNKED, 0, null, encoding)
    }
    val length = head.contentLength
    if (length != null) {
        return ResponseFraming(
            FramingKind.CONTENT_LENGTH,
            length,
            if (transformsLength) null else length,
            encoding,
        )
    }
    return ResponseFraming(FramingKind.CLOSE, 0, null, encoding)
}

private class ContentLengthInputStream(
    private val source: InputStream,
    private var remaining: Long,
) : InputStream() {
    override fun read(): Int {
        if (remaining <= 0) return -1
        val value = source.read()
        if (value < 0) throw HttpFailure("truncated_body", "Response body is truncated")
        remaining -= 1
        return value
    }

    override fun read(buffer: ByteArray, offset: Int, length: Int): Int {
        if (length == 0) return 0
        if (remaining <= 0) return -1
        val wanted = minOf(length.toLong(), remaining).toInt()
        val count = source.read(buffer, offset, wanted)
        if (count < 0) throw HttpFailure("truncated_body", "Response body is truncated")
        remaining -= count
        return count
    }
}

private class ChunkedInputStream(
    private val source: InputStream,
) : InputStream() {
    private var remainingInChunk = 0L
    private var needChunkTerminator = false
    private var finished = false

    override fun read(): Int {
        val single = ByteArray(1)
        val count = read(single, 0, 1)
        return if (count < 0) -1 else single[0].toInt() and 0xFF
    }

    override fun read(buffer: ByteArray, offset: Int, length: Int): Int {
        if (length == 0) return 0
        if (finished) return -1
        if (needChunkTerminator) {
            consumeChunkTerminator()
            needChunkTerminator = false
        }
        if (remainingInChunk == 0L) {
            val line = readChunkLine()
            val size = parseChunkSize(line)
            if (size == 0L) {
                consumeTrailers()
                finished = true
                return -1
            }
            remainingInChunk = size
        }
        val wanted = minOf(length.toLong(), remainingInChunk).toInt()
        val count = source.read(buffer, offset, wanted)
        if (count < 0) throw HttpFailure("truncated_body", "Response chunk is truncated")
        if (count == 0) return 0
        remainingInChunk -= count
        if (remainingInChunk == 0L) needChunkTerminator = true
        return count
    }

    private fun readChunkLine(): String {
        val out = ByteArrayOutputStream()
        while (true) {
            val value = source.read()
            if (value < 0) throw HttpFailure("truncated_body", "Response chunk stream is truncated")
            if (value == '\n'.code) {
                val bytes = out.toByteArray()
                if (bytes.isEmpty() || bytes[bytes.size - 1] != '\r'.code.toByte()) {
                    throw HttpFailure("malformed_chunk", "Chunk line is missing CRLF")
                }
                return String(bytes, 0, bytes.size - 1, Charsets.ISO_8859_1)
            }
            out.write(value)
            if (out.size() > MAX_CHUNK_LINE) {
                throw HttpFailure("malformed_chunk", "Chunk line is too large")
            }
        }
    }

    private fun parseChunkSize(line: String): Long {
        val separator = line.indexOf(';')
        val sizeText = (if (separator >= 0) line.substring(0, separator) else line)
            .trim { it == ' ' || it == '\t' }
        if (sizeText.isEmpty() || sizeText.length > MAX_HEX_CHUNK_DIGITS) {
            throw HttpFailure("malformed_chunk", "Invalid chunk size")
        }
        if (!sizeText.all { it in '0'..'9' || it in 'a'..'f' || it in 'A'..'F' }) {
            throw HttpFailure("malformed_chunk", "Invalid chunk size")
        }
        return sizeText.toLongOrNull(16)
            ?: throw HttpFailure("malformed_chunk", "Chunk size is out of range")
    }

    private fun consumeChunkTerminator() {
        val cr = source.read()
        val lf = source.read()
        if (cr < 0 || lf < 0) throw HttpFailure("truncated_body", "Response chunk terminator is truncated")
        if (cr != '\r'.code || lf != '\n'.code) {
            throw HttpFailure("malformed_chunk", "Invalid chunk terminator")
        }
    }

    private fun consumeTrailers() {
        while (true) {
            val line = readChunkLine()
            if (line.isEmpty()) return
            if (line[0] == ' ' || line[0] == '\t' || !line.contains(':')) {
                throw HttpFailure("malformed_chunk", "Malformed chunk trailer")
            }
        }
    }
}

private fun mapFailure(error: Exception): Pair<String, String> = when {
    error is SocketTimeoutException -> "timeout" to "OpenCode request timed out"
    error is SSLException -> "tls_failed" to (error.message ?: "TLS validation failed")
    error is EOFException -> "truncated_body" to "Response body is truncated"
    error is ZipException -> "decode_failed" to "Compressed response body could not be decoded"
    error is IOException -> "connection_failed" to (error.message ?: "Network operation failed")
    else -> "request_failed" to (error.message ?: "OpenCode request failed")
}
