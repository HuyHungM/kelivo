package com.psyche.kelivo

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.FlutterException
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.StandardMethodCodec
import java.io.ByteArrayOutputStream
import java.io.Closeable
import java.io.EOFException
import java.io.InputStream
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket
import java.net.SocketAddress
import java.nio.ByteBuffer
import java.security.KeyStore
import java.security.Provider
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import javax.net.ssl.HandshakeCompletedListener
import javax.net.ssl.KeyManagerFactory
import javax.net.ssl.SSLContext
import javax.net.ssl.SSLServerSocket
import javax.net.ssl.SSLSession
import javax.net.ssl.SSLSocket
import javax.net.ssl.SSLSocketFactory
import javax.net.ssl.TrustManagerFactory

internal val TEST_REQUIRED_CIPHERS = listOf(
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

internal fun conscryptProvider(): Provider =
    Class.forName("org.conscrypt.Conscrypt")
        .getMethod("newProvider")
        .invoke(null) as Provider

internal fun loadPkcs12(resource: String): KeyStore {
    val stream = requireNotNull(
        Thread.currentThread().contextClassLoader?.getResourceAsStream(resource),
    ) { "Missing test resource $resource" }
    return stream.use { input ->
        KeyStore.getInstance("PKCS12").apply { load(input, "changeit".toCharArray()) }
    }
}

internal fun serverSslContext(resource: String): SSLContext {
    val keyStore = loadPkcs12(resource)
    val kmf = KeyManagerFactory.getInstance(KeyManagerFactory.getDefaultAlgorithm())
    kmf.init(keyStore, "changeit".toCharArray())
    return SSLContext.getInstance("TLS").apply { init(kmf.keyManagers, null, null) }
}

internal fun conscryptClientSslContext(trustedResources: List<String>): SSLContext {
    val trustStore = KeyStore.getInstance(KeyStore.getDefaultType()).apply { load(null) }
    trustedResources.forEachIndexed { index, resource ->
        val keyStore = loadPkcs12(resource)
        val alias = keyStore.aliases().nextElement()
        trustStore.setCertificateEntry("trust-$index", keyStore.getCertificate(alias))
    }
    val tmf = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm())
    tmf.init(trustStore)
    return SSLContext.getInstance("TLS", conscryptProvider()).apply {
        init(null, tmf.trustManagers, null)
    }
}

/** A connected local socket that still accepts the logical upstream connect call. */
internal class LocalConnectSocket(
    private val localPort: Int,
    private val latencyMs: Long = 0,
) : Socket() {
    private val delegate = Socket()
    private val lock = Any()
    var closeCalls = 0
        private set

    override fun connect(endpoint: SocketAddress?) {
        connect(endpoint, 0)
    }

    override fun connect(endpoint: SocketAddress?, timeout: Int) {
        if (latencyMs > 0) Thread.sleep(latencyMs)
        val local = InetSocketAddress(InetAddress.getByName("127.0.0.1"), localPort)
        if (timeout > 0) delegate.connect(local, timeout) else delegate.connect(local)
    }

    override fun getInputStream(): InputStream = delegate.getInputStream()
    override fun getOutputStream() = delegate.getOutputStream()
    override fun close() {
        synchronized(lock) { closeCalls += 1 }
        delegate.close()
    }
    override fun isClosed(): Boolean = delegate.isClosed
    override fun isConnected(): Boolean = delegate.isConnected
    override fun isBound(): Boolean = delegate.isBound
    override fun getLocalPort(): Int = delegate.localPort
    override fun getPort(): Int = delegate.port
    override fun getInetAddress(): InetAddress? = delegate.inetAddress
    override fun getRemoteSocketAddress(): SocketAddress? = delegate.remoteSocketAddress
    override fun getLocalSocketAddress(): SocketAddress? = delegate.localSocketAddress
    override fun getSoTimeout(): Int = delegate.soTimeout
    override fun setSoTimeout(timeout: Int) { delegate.soTimeout = timeout }
    override fun setTcpNoDelay(on: Boolean) { delegate.tcpNoDelay = on }
    override fun setKeepAlive(on: Boolean) { delegate.keepAlive = on }
    override fun setReuseAddress(on: Boolean) { delegate.reuseAddress = on }
    override fun shutdownInput() = delegate.shutdownInput()
    override fun shutdownOutput() = delegate.shutdownOutput()
    override fun toString(): String = delegate.toString()
}

/** A socket whose connect blocks until close() is called. */
internal class BlockingConnectSocket : Socket() {
    val connectStarted = java.util.concurrent.CountDownLatch(1)
    private val closed = java.util.concurrent.CountDownLatch(1)
    private val lock = Any()
    var closeCalls = 0
        private set

    override fun connect(endpoint: SocketAddress?) = connect(endpoint, 0)
    override fun connect(endpoint: SocketAddress?, timeout: Int) {
        connectStarted.countDown()
        if (!closed.await(5, TimeUnit.SECONDS)) throw java.net.SocketTimeoutException("not cancelled")
        throw java.net.SocketException("Socket closed")
    }
    override fun close() {
        synchronized(lock) { closeCalls += 1 }
        closed.countDown()
    }
    override fun isClosed(): Boolean = closed.count == 0L
}

internal class LocalTlsServer(
    private val certResource: String,
    private val handler: (SSLSocket) -> Unit,
) : Closeable {
    private val serverSocket =
        serverSslContext(certResource).serverSocketFactory
            .createServerSocket(0, 4, InetAddress.getByName("127.0.0.1")) as SSLServerSocket
    private val executor = Executors.newCachedThreadPool()
    @Volatile var failure: Throwable? = null
    val port: Int get() = serverSocket.localPort
    private val future = executor.submit {
        try {
            serverSocket.accept().use { accepted ->
                val socket = accepted as SSLSocket
                socket.soTimeout = 5000
                socket.startHandshake()
                handler(socket)
            }
        } catch (error: Throwable) {
            failure = error
        }
    }

    fun await() {
        future.get(5, TimeUnit.SECONDS)
        failure?.let { throw AssertionError("Local TLS server failed", it) }
    }

    override fun close() {
        serverSocket.close()
        executor.shutdownNow()
        try {
            future.get(200, TimeUnit.MILLISECONDS)
        } catch (_: Throwable) {
        }
    }
}

/** A raw TCP listener that stalls before accepting any TLS bytes. */
internal class StallingTcpServer : Closeable {
    private val serverSocket = ServerSocket(0, 4, InetAddress.getByName("127.0.0.1"))
    private val executor = Executors.newCachedThreadPool()
    val accepted = java.util.concurrent.CountDownLatch(1)
    val port: Int get() = serverSocket.localPort

    init {
        executor.submit {
            try {
                serverSocket.accept().use {
                    accepted.countDown()
                    Thread.sleep(5000)
                }
            } catch (_: Throwable) {
            }
        }
    }

    override fun close() {
        serverSocket.close()
        executor.shutdownNow()
    }
}

internal fun readHttpRequest(input: InputStream): Triple<String, Map<String, String>, ByteArray> {
    val head = readUntil(input, "\r\n\r\n").toString(Charsets.ISO_8859_1)
    val lines = head.split("\r\n")
    val headers = LinkedHashMap<String, String>()
    for (line in lines.drop(1)) {
        val colon = line.indexOf(':')
        if (colon <= 0) throw AssertionError("Malformed request header: $line")
        val name = line.substring(0, colon)
        val value = line.substring(colon + 1).trim()
        headers[headers.keys.firstOrNull { it.equals(name, true) } ?: name] = value
    }
    val length = headers.entries
        .firstOrNull { it.key.equals("content-length", true) }?.value?.toInt() ?: 0
    val body = readExactly(input, length)
    return Triple(lines.first(), headers, body)
}

internal fun readUntil(input: InputStream, delimiter: String): ByteArray {
    val marker = delimiter.toByteArray(Charsets.ISO_8859_1)
    val out = ByteArrayOutputStream()
    while (true) {
        val b = input.read()
        if (b == -1) throw EOFException("EOF before $delimiter")
        out.write(b)
        val bytes = out.toByteArray()
        if (bytes.size >= marker.size &&
            bytes.copyOfRange(bytes.size - marker.size, bytes.size).contentEquals(marker)
        ) {
            return bytes.copyOfRange(0, bytes.size - marker.size)
        }
    }
}

internal fun readExactly(input: InputStream, length: Int): ByteArray {
    val out = ByteArray(length)
    var offset = 0
    while (offset < length) {
        val n = input.read(out, offset, length - offset)
        if (n < 0) throw EOFException("EOF after $offset of $length bytes")
        offset += n
    }
    return out
}

internal fun SSLSocket.writeRaw(text: String) {
    outputStream.write(text.toByteArray(Charsets.ISO_8859_1))
    outputStream.flush()
}

internal fun SSLSocket.writeRaw(bytes: ByteArray) {
    outputStream.write(bytes)
    outputStream.flush()
}

internal class FakeMessenger : BinaryMessenger {
    val codec = StandardMethodCodec.INSTANCE
    val events = ArrayList<MethodCall>()
    var channelName: String? = null
    var handler: BinaryMessenger.BinaryMessageHandler? = null
    var onEvent: ((MethodCall) -> Unit)? = null
    var sendsOffMainThread = 0
        private set

    override fun setMessageHandler(channel: String, handler: BinaryMessenger.BinaryMessageHandler?) {
        channelName = channel
        this.handler = handler
    }

    override fun send(channel: String, message: ByteBuffer?) {
        send(channel, message, null)
    }

    override fun send(channel: String, message: ByteBuffer?, callback: BinaryMessenger.BinaryReply?) {
        if (android.os.Looper.myLooper() != android.os.Looper.getMainLooper()) {
            sendsOffMainThread += 1
        }
        val call = codec.decodeMethodCall(requireNotNull(message).apply { flip() })
        events += call
        onEvent?.invoke(call)
        callback?.reply(null)
    }

    data class Reply(val value: Any? = null, val error: FlutterException? = null)

    fun call(method: String, args: Any?): Reply {
        var reply: Reply? = null
        val encoded = codec.encodeMethodCall(MethodCall(method, args)).apply { flip() }
        requireNotNull(handler).onMessage(encoded) { buffer ->
            val bytes = requireNotNull(buffer).apply { flip() }
            reply = try {
                Reply(value = codec.decodeEnvelope(bytes))
            } catch (error: FlutterException) {
                Reply(error = error)
            }
        }
        return requireNotNull(reply)
    }

    fun eventMethods(): List<String> = events.map { it.method }

    @Suppress("UNCHECKED_CAST")
    fun eventArgs(index: Int): Map<String, Any?> =
        events[index].arguments as Map<String, Any?>
}

internal fun defaultStartArgs(
    id: String = "opencode-1",
    url: String = "https://opencode.ai/inference/v1/chat/completions",
    method: String = "POST",
    headers: Map<String, String> = linkedMapOf(
        "Authorization" to "Bearer test-token",
        "Content-Type" to "application/json",
        "content-length" to "2",
    ),
    body: ByteArray = "{}".toByteArray(),
    proxy: Map<String, Any?>? = null,
    timeoutMs: Int = 5000,
): Map<String, Any?> = linkedMapOf(
    "id" to id,
    "url" to url,
    "method" to method,
    "headers" to headers,
    "body" to body,
    "proxy" to proxy,
    "timeoutMs" to timeoutMs,
)

internal fun clientTlsFactoryFor(vararg trustedResources: String): SSLSocketFactory =
    conscryptClientSslContext(trustedResources.toList()).socketFactory

/** Reports a supported suite list missing the OpenCode requirements, without any real handshake. */
internal class UnsupportedCipherSslSocketFactory : SSLSocketFactory() {
    override fun getDefaultCipherSuites(): Array<String> = emptyArray()

    override fun getSupportedCipherSuites(): Array<String> = emptyArray()

    override fun createSocket(s: Socket?, host: String?, port: Int, autoClose: Boolean): Socket =
        UnsupportedCipherSslSocket(s)

    override fun createSocket(host: String?, port: Int): Socket = throw UnsupportedOperationException()

    override fun createSocket(host: String?, port: Int, localHost: InetAddress?, localPort: Int): Socket =
        throw UnsupportedOperationException()

    override fun createSocket(host: InetAddress?, port: Int): Socket = throw UnsupportedOperationException()

    override fun createSocket(
        address: InetAddress?,
        port: Int,
        localAddress: InetAddress?,
        localPort: Int,
    ): Socket = throw UnsupportedOperationException()
}

private class UnsupportedCipherSslSocket(private val delegate: Socket?) : SSLSocket() {
    override fun getSupportedCipherSuites(): Array<String> = arrayOf("TLS_AES_128_GCM_SHA256")

    override fun getEnabledCipherSuites(): Array<String> = emptyArray()

    override fun setEnabledCipherSuites(suites: Array<out String>?) = Unit

    override fun getSupportedProtocols(): Array<String> = arrayOf("TLSv1.3", "TLSv1.2")

    override fun getEnabledProtocols(): Array<String> = emptyArray()

    override fun setEnabledProtocols(protocols: Array<out String>?) = Unit

    override fun getSession(): SSLSession = throw UnsupportedOperationException()

    override fun addHandshakeCompletedListener(listener: HandshakeCompletedListener?) = Unit

    override fun removeHandshakeCompletedListener(listener: HandshakeCompletedListener?) = Unit

    override fun startHandshake() = throw UnsupportedOperationException()

    override fun setUseClientMode(mode: Boolean) = Unit

    override fun getUseClientMode(): Boolean = true

    override fun setNeedClientAuth(need: Boolean) = Unit

    override fun getNeedClientAuth(): Boolean = false

    override fun setWantClientAuth(want: Boolean) = Unit

    override fun getWantClientAuth(): Boolean = false

    override fun setEnableSessionCreation(flag: Boolean) = Unit

    override fun getEnableSessionCreation(): Boolean = false

    override fun close() {
        delegate?.close()
    }
}

internal class RecordingSslSocketFactory(
    private val delegate: SSLSocketFactory,
) : SSLSocketFactory() {
    @Volatile var last: SSLSocket? = null

    override fun getDefaultCipherSuites(): Array<String> = delegate.defaultCipherSuites
    override fun getSupportedCipherSuites(): Array<String> = delegate.supportedCipherSuites
    override fun createSocket(s: Socket?, host: String?, port: Int, autoClose: Boolean): Socket =
        delegate.createSocket(s, host, port, autoClose).also { last = it as SSLSocket }

    override fun createSocket(host: String?, port: Int): Socket =
        delegate.createSocket(host, port)

    override fun createSocket(host: String?, port: Int, localHost: java.net.InetAddress?, localPort: Int): Socket =
        delegate.createSocket(host, port, localHost, localPort)

    override fun createSocket(host: java.net.InetAddress?, port: Int): Socket =
        delegate.createSocket(host, port)

    override fun createSocket(
        address: java.net.InetAddress?,
        port: Int,
        localAddress: java.net.InetAddress?,
        localPort: Int,
    ): Socket = delegate.createSocket(address, port, localAddress, localPort)
}
