package com.psyche.kelivo

import java.io.ByteArrayOutputStream
import java.io.Closeable
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket
import java.net.SocketAddress
import java.net.URI
import java.util.Base64
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import javax.net.ssl.SSLSocket
import javax.net.ssl.SSLSocketFactory
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

internal class ProxyTestCall : OpenCodeCall {
    data class HeaderRecord(
        val statusCode: Int,
        val reasonPhrase: String?,
        val headers: Map<String, String>,
        val contentLength: Long?,
    )

    val headersList = CopyOnWriteArrayList<HeaderRecord>()
    private val bodyOut = ByteArrayOutputStream()
    val errors = CopyOnWriteArrayList<Pair<String, String>>()
    val owned = CopyOnWriteArrayList<Socket>()
    @Volatile var cancelled = false
    private val completeCount = AtomicInteger()

    val completes: Int get() = completeCount.get()
    val terminalEvents: Int get() = completes + errors.size
    val bodyBytes: ByteArray get() = synchronized(bodyOut) { bodyOut.toByteArray() }

    override val isCancelled: Boolean get() = cancelled

    override fun own(socket: Socket) {
        owned += socket
        if (cancelled) runCatching { socket.close() }
    }

    override fun emitHeaders(
        statusCode: Int,
        reasonPhrase: String?,
        headers: Map<String, String>,
        contentLength: Long?,
    ) {
        headersList += HeaderRecord(statusCode, reasonPhrase, headers, contentLength)
    }

    override fun emitBody(bytes: ByteArray) {
        synchronized(bodyOut) { bodyOut.write(bytes) }
    }

    override fun cancel() {
        if (cancelled) return
        cancelled = true
        owned.forEach { runCatching { it.close() } }
    }

    override fun complete() {
        completeCount.incrementAndGet()
    }

    override fun fail(code: String, message: String) {
        errors += code to message
    }

    override fun acknowledge(sequence: Long) {}
}

/** Serves exactly one client; handler assertions surface through await(). */
internal class OneShotServer(
    private val tlsCertResource: String? = null,
    private val handler: (Socket) -> Unit,
) : Closeable {
    private val listener: ServerSocket = if (tlsCertResource == null) {
        ServerSocket(0, 4, InetAddress.getByName("127.0.0.1"))
    } else {
        serverSslContext(tlsCertResource).serverSocketFactory
            .createServerSocket(0, 4, InetAddress.getByName("127.0.0.1")) as ServerSocket
    }
    private val executor = Executors.newCachedThreadPool()
    @Volatile var failure: Throwable? = null
    @Volatile var handlerStarted = false
    val port: Int get() = listener.localPort
    private val future = executor.submit {
        try {
            listener.accept().use { accepted ->
                if (tlsCertResource != null) {
                    accepted.soTimeout = 5000
                    (accepted as SSLSocket).startHandshake()
                }
                accepted.soTimeout = 5000
                handlerStarted = true
                handler(accepted)
            }
        } catch (error: Throwable) {
            failure = error
        }
    }

    fun await() {
        future.get(5, TimeUnit.SECONDS)
        failure?.let { throw AssertionError("Proxy test server failed", it) }
    }

    override fun close() {
        listener.close()
        executor.shutdownNow()
        try {
            future.get(200, TimeUnit.MILLISECONDS)
        } catch (_: Throwable) {
        }
    }
}

internal class TrackingSockets {
    val endpoints = CopyOnWriteArrayList<String>()
    val sockets = CopyOnWriteArrayList<Socket>()
    val directConnections: Int get() = endpoints.count { it.startsWith("opencode.ai") }

    fun create(): Socket = TrackedProxySocket(endpoints).also { sockets += it }
}

private class TrackedProxySocket(
    private val endpoints: MutableList<String>,
) : Socket() {
    override fun connect(endpoint: SocketAddress?) = connect(endpoint, 0)

    override fun connect(endpoint: SocketAddress?, timeout: Int) {
        val address = endpoint as InetSocketAddress
        endpoints += "${address.hostString}:${address.port}"
        if (timeout > 0) super.connect(endpoint, timeout) else super.connect(endpoint)
    }
}

internal data class ConnectRecord(val line: String, val headers: Map<String, String>)

internal data class Socks5Record(
    val greetingVersion: Int,
    val greetingMethods: List<Int>,
    val authUsername: ByteArray?,
    val authPassword: ByteArray?,
    val targetHost: String?,
    val targetPort: Int?,
)

internal fun parseRequestHead(head: String): Pair<String, Map<String, String>> {
    val lines = head.split("\r\n")
    val headers = LinkedHashMap<String, String>()
    for (line in lines.drop(1)) {
        if (line.isEmpty()) continue
        val colon = line.indexOf(':')
        if (colon <= 0) throw AssertionError("Malformed head line: $line")
        val name = line.substring(0, colon)
        val value = line.substring(colon + 1).trim()
        headers[headers.keys.firstOrNull { it.equals(name, true) } ?: name] = value
    }
    return lines.first() to headers
}

internal fun relaySockets(client: Socket, origin: Socket) {
    val clientIn = client.getInputStream()
    val clientOut = client.getOutputStream()
    val originIn = origin.getInputStream()
    val originOut = origin.getOutputStream()
    val upstream = Thread({
        try {
            val buffer = ByteArray(8192)
            while (true) {
                val count = clientIn.read(buffer)
                if (count < 0) break
                originOut.write(buffer, 0, count)
                originOut.flush()
            }
        } catch (_: Throwable) {
        } finally {
            runCatching { origin.shutdownOutput() }
        }
    }, "proxy-relay-upstream").apply {
        isDaemon = true
        start()
    }
    try {
        val buffer = ByteArray(8192)
        while (true) {
            val count = originIn.read(buffer)
            if (count < 0) break
            clientOut.write(buffer, 0, count)
            clientOut.flush()
        }
    } catch (_: Throwable) {
    } finally {
        runCatching { client.close() }
        runCatching { origin.close() }
        runCatching { upstream.join(1000) }
    }
}

internal fun serveHttpConnect(
    socket: Socket,
    originPort: Int,
    records: MutableList<ConnectRecord>,
    response: String?,
    onRecorded: (() -> Unit)? = null,
) {
    val input = socket.getInputStream()
    val output = socket.getOutputStream()
    val head = readUntil(input, "\r\n\r\n").toString(Charsets.ISO_8859_1)
    val (line, headers) = parseRequestHead(head)
    records += ConnectRecord(line, headers)
    onRecorded?.invoke()
    if (response == null) {
        // Stall until cancellation closes the client connection.
        while (input.read() >= 0) {
        }
        return
    }
    output.write(response.toByteArray(Charsets.ISO_8859_1))
    output.flush()
    if (response.startsWith("HTTP/1.1 200")) {
        val origin = Socket("127.0.0.1", originPort)
        try {
            relaySockets(socket, origin)
        } finally {
            runCatching { origin.close() }
        }
    }
}

internal fun serveSocks5(
    socket: Socket,
    originPort: Int,
    expectedUsername: String?,
    expectedPassword: String?,
    records: MutableList<Socks5Record>,
    rejectAuth: Boolean = false,
    malformedMode: String? = null,
) {
    val input = socket.getInputStream()
    val output = socket.getOutputStream()
    val greeting = readExactly(input, 2)
    if ((greeting[0].toInt() and 0xFF) != 5) throw AssertionError("Unexpected SOCKS version")
    val methods = readExactly(input, greeting[1].toInt() and 0xFF).map { it.toInt() and 0xFF }
    if (malformedMode == "bad_version") {
        output.write(byteArrayOf(0x04, 0x00))
        output.flush()
        records += Socks5Record(5, methods, null, null, null, null)
        return
    }
    val needsAuth = expectedUsername != null
    val chosen = if (needsAuth) {
        if (methods.contains(0x02)) 0x02 else 0xFF
    } else {
        if (methods.contains(0x00)) 0x00 else 0xFF
    }
    if (chosen == 0xFF) {
        output.write(byteArrayOf(0x05, 0xFF.toByte()))
        output.flush()
        records += Socks5Record(5, methods, null, null, null, null)
        return
    }
    output.write(byteArrayOf(0x05, chosen.toByte()))
    output.flush()
    var usernameBytes: ByteArray? = null
    var passwordBytes: ByteArray? = null
    if (chosen == 0x02) {
        val authHead = readExactly(input, 2)
        if ((authHead[0].toInt() and 0xFF) != 1) throw AssertionError("Unexpected RFC 1929 version")
        val uname = readExactly(input, authHead[1].toInt() and 0xFF)
        val passLength = readExactly(input, 1)[0].toInt() and 0xFF
        val pass = readExactly(input, passLength)
        usernameBytes = uname
        passwordBytes = pass
        val accepted = !rejectAuth &&
            uname.contentEquals(expectedUsername.orEmpty().toByteArray(Charsets.UTF_8)) &&
            pass.contentEquals(expectedPassword.orEmpty().toByteArray(Charsets.UTF_8))
        if (!accepted) {
            output.write(byteArrayOf(0x01, 0x01))
            output.flush()
            records += Socks5Record(5, methods, uname, pass, null, null)
            return
        }
        output.write(byteArrayOf(0x01, 0x00))
        output.flush()
    }
    val header = readExactly(input, 4)
    if ((header[0].toInt() and 0xFF) != 5 || (header[1].toInt() and 0xFF) != 1) {
        throw AssertionError("Unexpected SOCKS5 connect request header")
    }
    val host = when (header[3].toInt() and 0xFF) {
        0x03 -> {
            val length = readExactly(input, 1)[0].toInt() and 0xFF
            readExactly(input, length).toString(Charsets.UTF_8)
        }
        0x01 -> InetAddress.getByAddress(readExactly(input, 4)).hostAddress ?: ""
        0x04 -> InetAddress.getByAddress(readExactly(input, 16)).hostAddress ?: ""
        else -> throw AssertionError("Unexpected SOCKS5 address type")
    }
    val portBytes = readExactly(input, 2)
    val port = ((portBytes[0].toInt() and 0xFF) shl 8) or (portBytes[1].toInt() and 0xFF)
    records += Socks5Record(5, methods, usernameBytes, passwordBytes, host, port)
    if (malformedMode == "truncate_after_request") return
    val origin = Socket("127.0.0.1", originPort)
    try {
        output.write(byteArrayOf(0x05, 0x00, 0x00, 0x01, 127, 0, 0, 1, 0, 0))
        output.flush()
        relaySockets(socket, origin)
    } finally {
        runCatching { origin.close() }
    }
}

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [28], manifest = Config.NONE)
class OpenCodeProxyTest {
    private fun request(proxy: OpenCodeProxy?, timeoutMs: Int = 5000) = OpenCodeRequest(
        "opencode-proxy-test",
        URI("https://opencode.ai/inference/v1/chat/completions"),
        "POST",
        linkedMapOf(
            "Authorization" to "Bearer origin-token",
            "Content-Type" to "application/json",
            "content-length" to "2",
        ),
        "{}".toByteArray(),
        proxy,
        timeoutMs,
    )

    private fun startOrigin(
        requests: MutableList<Triple<String, Map<String, String>, ByteArray>>,
    ) = LocalTlsServer("opencode.p12") { socket ->
        val captured = readHttpRequest(socket.inputStream)
        synchronized(requests) { requests += captured }
        socket.writeRaw(
            "HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok",
        )
    }

    private fun assertProxyError(
        proxy: OpenCodeProxy,
        expectedCode: String,
        tlsFactory: SSLSocketFactory = clientTlsFactoryFor("opencode.p12"),
    ): TrackingSockets {
        val sockets = TrackingSockets()
        val call = ProxyTestCall()
        executeOpenCodeRequest(
            request(proxy),
            call,
            socketFactory = { sockets.create() },
            tlsFactory = tlsFactory,
        )
        assertEquals("Call errors: ${call.errors}", 1, call.errors.size)
        assertEquals(expectedCode, call.errors.single().first)
        assertEquals(1, call.terminalEvents)
        assertTrue("Proxy failure must not open direct origin connections", sockets.directConnections == 0)
        assertTrue(call.headersList.isEmpty())
        assertTrue(call.bodyBytes.isEmpty())
        return sockets
    }

    @Test
    fun validatesProxyConfigurationAndSocksCredentialByteLimits() {
        val invalid = listOf(
            OpenCodeProxy("socks4", "proxy.test", 1080, null, null),
            OpenCodeProxy("HTTP", "proxy.test", 8080, null, null),
            OpenCodeProxy("http", "proxy.test", 0, null, null),
            OpenCodeProxy("http", "proxy.test", 65536, null, null),
            OpenCodeProxy("http", "", 8080, null, null),
            OpenCodeProxy("http", "proxy host", 8080, null, null),
            OpenCodeProxy("http", "http://proxy.test", 8080, null, null),
            OpenCodeProxy("http", "proxy/test", 8080, null, null),
            OpenCodeProxy("http", "proxy\n.test", 8080, null, null),
            OpenCodeProxy("http", "proxy\u0000.test", 8080, null, null),
            OpenCodeProxy("http", ".proxy.test", 8080, null, null),
            OpenCodeProxy("http", "proxy..test", 8080, null, null),
            OpenCodeProxy("http", "proxy.test", 8080, "user\tname", "pass"),
            OpenCodeProxy("http", "proxy.test", 8080, "user", "pass\r\n"),
            OpenCodeProxy("socks5", "proxy.test", 1080, "é".repeat(128), "pass"),
            OpenCodeProxy("socks5", "proxy.test", 1080, "user", "é".repeat(128)),
            OpenCodeProxy("socks5", "proxy.test", 1080, "user", null),
            OpenCodeProxy("socks5", "proxy.test", 1080, null, "pass"),
        )
        for (proxy in invalid) {
            val sockets = TrackingSockets()
            val call = ProxyTestCall()
            executeOpenCodeRequest(
                request(proxy),
                call,
                socketFactory = { sockets.create() },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            assertEquals("Unexpected events for $proxy", 1, call.errors.size)
            assertEquals("Unexpected code for $proxy", "invalid_proxy", call.errors.single().first)
            assertTrue("Invalid proxy must not open sockets", sockets.endpoints.isEmpty())
            assertTrue(call.headersList.isEmpty())
            assertEquals(0, call.completes)
        }
        validateOpenCodeProxy(OpenCodeProxy("socks5", "proxy.test", 1080, "é".repeat(127), " secret "))
        validateOpenCodeProxy(OpenCodeProxy("http", "proxy.test", 8080, "user name", " secret "))
    }

    @Test
    fun httpConnectProxyWorksWithAndWithoutAuthentication() {
        val variants = listOf<Pair<String?, String?>>(null to null, "user name" to " secret ")
        for ((username, password) in variants) {
            val originRequests = CopyOnWriteArrayList<Triple<String, Map<String, String>, ByteArray>>()
            val origin = startOrigin(originRequests)
            val connectRecords = CopyOnWriteArrayList<ConnectRecord>()
            val proxy = OneShotServer { socket ->
                serveHttpConnect(
                    socket,
                    origin.port,
                    connectRecords,
                    "HTTP/1.1 200 Connection Established\r\n\r\n",
                )
            }
            origin.use {
                proxy.use {
                    val sockets = TrackingSockets()
                    val call = ProxyTestCall()
                    executeOpenCodeRequest(
                        request(OpenCodeProxy("http", "127.0.0.1", proxy.port, username, password)),
                        call,
                        socketFactory = { sockets.create() },
                        tlsFactory = clientTlsFactoryFor("opencode.p12"),
                    )
                    assertEquals("call errors: ${call.errors}", 0, call.errors.size)
                    assertEquals(1, call.completes)
                    assertEquals(1, call.headersList.size)
                    assertEquals(200, call.headersList.single().statusCode)
                    assertEquals("ok", String(call.bodyBytes, Charsets.UTF_8))
                    assertEquals(listOf("127.0.0.1:${proxy.port}"), sockets.endpoints.toList())
                    assertEquals(0, sockets.directConnections)

                    val record = connectRecords.single()
                    assertEquals("CONNECT opencode.ai:443 HTTP/1.1", record.line)
                    assertEquals("opencode.ai:443", record.headers["Host"])
                    val expectedAuth = username?.let {
                        "Basic " + Base64.getEncoder().encodeToString(
                            "$it:${password ?: ""}".toByteArray(Charsets.UTF_8),
                        )
                    }
                    if (expectedAuth == null) {
                        assertFalse(record.headers.containsKey("Proxy-Authorization"))
                    } else {
                        assertEquals(expectedAuth, record.headers["Proxy-Authorization"])
                    }
                    val (requestLine, originHeaders) = originRequests.single().let { it.first to it.second }
                    assertEquals("POST /inference/v1/chat/completions HTTP/1.1", requestLine)
                    assertFalse(originHeaders.keys.any { it.equals("Proxy-Authorization", true) })
                    assertFalse(
                        originHeaders.values.any {
                            it.contains("Basic ") || it.contains("secret") || it.contains("user name")
                        },
                    )
                    proxy.await()
                    origin.await()
                }
            }
        }
    }

    @Test
    fun httpsConnectProxyVerifiesProxyTlsBeforeConnectWithAndWithoutAuthentication() {
        val variants = listOf<Pair<String?, String?>>(null to null, "user name" to " secret ")
        for ((username, password) in variants) {
            val originRequests = CopyOnWriteArrayList<Triple<String, Map<String, String>, ByteArray>>()
            val origin = startOrigin(originRequests)
            val connectRecords = CopyOnWriteArrayList<ConnectRecord>()
            val proxy = OneShotServer(tlsCertResource = "proxy.p12") { socket ->
                serveHttpConnect(
                    socket,
                    origin.port,
                    connectRecords,
                    "HTTP/1.1 200 Connection Established\r\n\r\n",
                )
            }
            origin.use {
                proxy.use {
                    val sockets = TrackingSockets()
                    val call = ProxyTestCall()
                    executeOpenCodeRequest(
                        request(OpenCodeProxy("https", "127.0.0.1", proxy.port, username, password)),
                        call,
                        socketFactory = { sockets.create() },
                        tlsFactory = clientTlsFactoryFor("proxy.p12", "opencode.p12"),
                    )
                    assertEquals("call errors: ${call.errors}", 0, call.errors.size)
                    assertEquals(1, call.completes)
                    assertEquals(200, call.headersList.single().statusCode)
                    assertEquals("ok", String(call.bodyBytes, Charsets.UTF_8))
                    val record = connectRecords.single()
                    assertEquals("CONNECT opencode.ai:443 HTTP/1.1", record.line)
                    val expectedAuth = username?.let {
                        "Basic " + Base64.getEncoder().encodeToString(
                            "$it:${password ?: ""}".toByteArray(Charsets.UTF_8),
                        )
                    }
                    if (expectedAuth == null) {
                        assertFalse(record.headers.containsKey("Proxy-Authorization"))
                    } else {
                        assertEquals(expectedAuth, record.headers["Proxy-Authorization"])
                    }
                    val originHeaders = originRequests.single().second
                    assertFalse(originHeaders.keys.any { it.equals("Proxy-Authorization", true) })
                    assertFalse(originHeaders.values.any { it.contains("secret") || it.contains("user name") })
                    assertEquals(0, sockets.directConnections)
                    proxy.await()
                    origin.await()
                }
            }
        }
    }

    @Test
    fun httpsProxyRejectsUntrustedCertificateAndWrongHostnameBeforeConnect() {
        val originRequests = CopyOnWriteArrayList<Triple<String, Map<String, String>, ByteArray>>()
        val origin = startOrigin(originRequests)
        origin.use {
            // Untrusted proxy certificate chain.
            val untrusted = OneShotServer(tlsCertResource = "wrong.p12") { socket ->
                serveHttpConnect(socket, origin.port, CopyOnWriteArrayList(), "HTTP/1.1 200 OK\r\n\r\n")
            }
            untrusted.use {
                val sockets = assertProxyError(
                    OpenCodeProxy("https", "127.0.0.1", untrusted.port),
                    "tls_failed",
                    clientTlsFactoryFor("proxy.p12", "opencode.p12"),
                )
                assertFalse("Proxy TLS must fail before CONNECT is sent", untrusted.handlerStarted)
                assertEquals(listOf("127.0.0.1:${untrusted.port}"), sockets.endpoints.toList())
            }
            // Trusted certificate for a different hostname (opencode.ai vs 127.0.0.1).
            val wrongHost = OneShotServer(tlsCertResource = "opencode.p12") { socket ->
                serveHttpConnect(socket, origin.port, CopyOnWriteArrayList(), "HTTP/1.1 200 OK\r\n\r\n")
            }
            wrongHost.use {
                assertProxyError(
                    OpenCodeProxy("https", "127.0.0.1", wrongHost.port),
                    "tls_failed",
                    clientTlsFactoryFor("proxy.p12", "opencode.p12"),
                )
                assertFalse("Proxy hostname must be verified before CONNECT", wrongHost.handlerStarted)
            }
            assertTrue(originRequests.isEmpty())
        }
    }

    @Test
    fun socks5ProxyWorksWithAndWithoutAuthenticationAndPreservesUtf8Credentials() {
        val variants = listOf<Triple<String?, String?, List<Int>>>(
            Triple(null, null, listOf(0)),
            Triple("üser name", " secret ü ", listOf(0, 2)),
        )
        for ((username, password, expectedMethods) in variants) {
            val originRequests = CopyOnWriteArrayList<Triple<String, Map<String, String>, ByteArray>>()
            val origin = startOrigin(originRequests)
            val records = CopyOnWriteArrayList<Socks5Record>()
            val proxy = OneShotServer { socket ->
                serveSocks5(socket, origin.port, username, password, records)
            }
            origin.use {
                proxy.use {
                    val sockets = TrackingSockets()
                    val call = ProxyTestCall()
                    executeOpenCodeRequest(
                        request(OpenCodeProxy("socks5", "127.0.0.1", proxy.port, username, password)),
                        call,
                        socketFactory = { sockets.create() },
                        tlsFactory = clientTlsFactoryFor("opencode.p12"),
                    )
                    assertEquals("call errors: ${call.errors}", 0, call.errors.size)
                    assertEquals(1, call.completes)
                    assertEquals(200, call.headersList.single().statusCode)
                    assertEquals("ok", String(call.bodyBytes, Charsets.UTF_8))
                    val record = records.single()
                    assertEquals(5, record.greetingVersion)
                    assertEquals(expectedMethods, record.greetingMethods)
                    if (username == null) {
                        assertNull(record.authUsername)
                        assertNull(record.authPassword)
                    } else {
                        assertArrayEquals(username.toByteArray(Charsets.UTF_8), record.authUsername)
                        assertArrayEquals((password ?: "").toByteArray(Charsets.UTF_8), record.authPassword)
                    }
                    assertEquals("opencode.ai", record.targetHost)
                    assertEquals(443, record.targetPort)
                    assertEquals(0, sockets.directConnections)
                    val originHeaders = originRequests.single().second
                    assertFalse(originHeaders.keys.any { it.equals("Proxy-Authorization", true) })
                    assertFalse(originHeaders.values.any { it.contains("secret") || it.contains("user") })
                    proxy.await()
                    origin.await()
                }
            }
        }
    }

    @Test
    fun proxyRejectsAuthenticationMalformedOrTruncatedHandshakesWithoutDirectFallback() {
        // HTTP proxy authentication rejection.
        oneShot().use { server ->
            assertProxyError(
                OpenCodeProxy("http", "127.0.0.1", server.port, "user", "pass"),
                "proxy_auth_failed",
            )
        }
        // Malformed HTTP proxy response.
        OneShotServer { socket ->
            serveHttpConnect(
                socket,
                0,
                CopyOnWriteArrayList(),
                "NOT HTTP\r\n\r\n",
            )
        }.use { server ->
            assertProxyError(OpenCodeProxy("http", "127.0.0.1", server.port), "proxy_handshake_failed")
        }
        // Truncated HTTP proxy response (closes before the header terminator).
        OneShotServer { socket ->
            serveHttpConnect(
                socket,
                0,
                CopyOnWriteArrayList(),
                "HTTP/1.1 200 Connection Established\r\n",
            )
        }.use { server ->
            assertProxyError(OpenCodeProxy("http", "127.0.0.1", server.port), "proxy_handshake_failed")
        }
        // SOCKS5 authentication rejected by the server.
        OneShotServer { socket ->
            serveSocks5(
                socket,
                0,
                "user",
                "pass",
                CopyOnWriteArrayList(),
                rejectAuth = true,
            )
        }.use { server ->
            assertProxyError(
                OpenCodeProxy("socks5", "127.0.0.1", server.port, "user", "pass"),
                "proxy_auth_failed",
            )
        }
        // SOCKS5 server accepts no offered method (client without credentials).
        OneShotServer { socket ->
            serveSocks5(socket, 0, "user", "pass", CopyOnWriteArrayList())
        }.use { server ->
            assertProxyError(OpenCodeProxy("socks5", "127.0.0.1", server.port), "proxy_auth_failed")
        }
        // SOCKS5 reply with an invalid version.
        OneShotServer { socket ->
            serveSocks5(
                socket,
                0,
                null,
                null,
                CopyOnWriteArrayList(),
                malformedMode = "bad_version",
            )
        }.use { server ->
            assertProxyError(OpenCodeProxy("socks5", "127.0.0.1", server.port), "proxy_handshake_failed")
        }
        // SOCKS5 connection closed before the connect reply.
        OneShotServer { socket ->
            serveSocks5(
                socket,
                0,
                null,
                null,
                CopyOnWriteArrayList(),
                malformedMode = "truncate_after_request",
            )
        }.use { server ->
            assertProxyError(OpenCodeProxy("socks5", "127.0.0.1", server.port), "proxy_handshake_failed")
        }
    }

    private fun oneShot(): OneShotServer {
        // HTTP proxy that rejects authentication with 407.
        val server = OneShotServer { socket ->
            serveHttpConnect(
                socket,
                0,
                CopyOnWriteArrayList(),
                "HTTP/1.1 407 Proxy Authentication Required\r\nContent-Length: 0\r\n\r\n",
            )
        }
        return server
    }

    @Test
    fun unavailableProxyFailsWithoutDirectFallback() {
        val deadPort = ServerSocket(0, 1, InetAddress.getByName("127.0.0.1")).use { it.localPort }
        val proxy = OpenCodeProxy("http", "127.0.0.1", deadPort, "user name", " secret ")
        val sockets = assertProxyError(proxy, "connection_failed")
        assertEquals(listOf("127.0.0.1:$deadPort"), sockets.endpoints.toList())
    }

    @Test
    fun cancellationDuringTunnelNegotiationClosesSocketWithoutTerminalEvent() {
        val records = CopyOnWriteArrayList<ConnectRecord>()
        val received = CountDownLatch(1)
        val proxy = OneShotServer { socket ->
            serveHttpConnect(socket, 0, records, null) { received.countDown() }
        }
        proxy.use {
            val sockets = TrackingSockets()
            val call = ProxyTestCall()
            val worker = Thread {
                executeOpenCodeRequest(
                    request(OpenCodeProxy("http", "127.0.0.1", proxy.port)),
                    call,
                    socketFactory = { sockets.create() },
                    tlsFactory = clientTlsFactoryFor("opencode.p12"),
                )
            }
            worker.start()
            assertTrue("Proxy never received CONNECT", received.await(5, TimeUnit.SECONDS))
            call.cancel()
            worker.join(3000)
            assertFalse("Worker did not stop after cancellation", worker.isAlive)
            assertEquals(0, call.errors.size)
            assertEquals(0, call.completes)
            assertTrue(call.headersList.isEmpty())
            assertTrue(call.owned.isNotEmpty() && call.owned.all { it.isClosed })
            assertEquals(1, records.size)
            assertEquals(0, sockets.directConnections)
        }
    }
}
