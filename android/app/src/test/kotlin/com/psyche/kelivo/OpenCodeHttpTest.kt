package com.psyche.kelivo

import java.io.ByteArrayOutputStream
import java.net.Socket
import java.net.URI
import java.util.concurrent.atomic.AtomicInteger
import java.util.zip.DeflaterOutputStream
import java.util.zip.GZIPOutputStream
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

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [28], manifest = Config.NONE)
class OpenCodeHttpTest {
    private sealed interface CallEvent
    private data class HeadersEvent(
        val statusCode: Int,
        val reasonPhrase: String?,
        val headers: Map<String, String>,
        val contentLength: Long?,
    ) : CallEvent
    private data class BodyEvent(val bytes: ByteArray) : CallEvent
    private data class ErrorEvent(val code: String, val message: String) : CallEvent
    private data object CompleteEvent : CallEvent

    private class FakeCall : OpenCodeCall {
        val events = ArrayList<CallEvent>()
        val ownedSockets = ArrayList<Socket>()
        var cancelled = false
        var onBody: (ByteArray) -> Unit = {}

        override val isCancelled: Boolean get() = cancelled
        val headers: List<HeadersEvent> get() = events.filterIsInstance<HeadersEvent>()
        val bodies: List<BodyEvent> get() = events.filterIsInstance<BodyEvent>()
        val errors: List<ErrorEvent> get() = events.filterIsInstance<ErrorEvent>()
        val completes: Int get() = events.count { it === CompleteEvent }
        val bodyBytes: ByteArray
            get() = bodies.fold(ByteArray(0)) { acc, event -> acc + event.bytes }

        override fun own(socket: Socket) {
            ownedSockets += socket
            if (cancelled) runCatching { socket.close() }
        }

        override fun emitHeaders(
            statusCode: Int,
            reasonPhrase: String?,
            headers: Map<String, String>,
            contentLength: Long?,
        ) {
            events += HeadersEvent(statusCode, reasonPhrase, headers, contentLength)
        }

        override fun emitBody(bytes: ByteArray) {
            events += BodyEvent(bytes.copyOf())
            onBody(bytes)
        }

        override fun cancel() {
            if (cancelled) return
            cancelled = true
            ownedSockets.forEach { runCatching { it.close() } }
        }

        override fun complete() {
            events += CompleteEvent
        }

        override fun fail(code: String, message: String) {
            events += ErrorEvent(code, message)
        }

        override fun acknowledge(sequence: Long) {}
    }

    private fun request(
        uri: String = "https://opencode.ai/inference/v1/chat/completions",
        method: String = "POST",
        headers: Map<String, String> = linkedMapOf(
            "Authorization" to "Bearer test-token",
            "Content-Type" to "application/json",
        ),
        body: ByteArray = "{}".toByteArray(),
        proxy: OpenCodeProxy? = null,
        timeoutMs: Int = 5000,
    ) = OpenCodeRequest("opencode-test", URI(uri), method, headers, body, proxy, timeoutMs)

    private fun assertValidationFailure(expectedCode: String, subject: OpenCodeRequest) {
        val opened = AtomicInteger()
        val call = FakeCall()
        executeOpenCodeRequest(
            subject,
            call,
            socketFactory = {
                opened.incrementAndGet()
                throw AssertionError("Validation must not create a socket")
            },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
        )
        assertEquals("Call events: ${call.events}", 1, call.errors.size)
        assertEquals(expectedCode, call.errors.single().code)
        assertEquals(0, opened.get())
        assertTrue(call.headers.isEmpty())
        assertTrue(call.bodies.isEmpty())
        assertEquals(0, call.completes)
    }

    @Test
    fun pinsAcceptedReferenceCipherList() {
        assertEquals(TEST_REQUIRED_CIPHERS, OPENCODE_REQUIRED_CIPHER_SUITES)
    }

    @Test
    fun validatesOriginEndpointMethodHeadersTimeoutAndProxyBeforeAnyIo() {
        assertValidationFailure("invalid_url", request(uri = "http://opencode.ai/inference/v1/chat/completions"))
        assertValidationFailure("invalid_url", request(uri = "https://evil.test/inference/v1/chat/completions"))
        assertValidationFailure("invalid_url", request(uri = "https://opencode.ai:8443/inference/v1/chat/completions"))
        assertValidationFailure("invalid_url", request(uri = "https://user@opencode.ai/inference/v1/chat/completions"))
        assertValidationFailure("invalid_url", request(uri = "https://opencode.ai/inference/v1/chat/completions#frag"))
        assertValidationFailure("invalid_endpoint", request(uri = "https://opencode.ai/inference/v1/other"))
        assertValidationFailure("invalid_endpoint", request(method = "GET"))
        assertValidationFailure("invalid_endpoint", request(uri = "https://opencode.ai/inference/v1/models", method = "POST"))
        assertValidationFailure("invalid_method", request(method = "PATCH"))
        assertValidationFailure("invalid_method", request(method = "post"))
        assertValidationFailure("invalid_header", request(headers = mapOf("X-Test" to "a\r\nb")))
        assertValidationFailure("invalid_header", request(headers = mapOf("X-Bad:Name" to "v")))
        assertValidationFailure("invalid_header", request(headers = mapOf("Host" to "opencode.ai")))
        assertValidationFailure("invalid_header", request(headers = mapOf("Transfer-Encoding" to "chunked")))
        assertValidationFailure("invalid_header", request(headers = mapOf("content-length" to "9")))
        assertValidationFailure(
            "invalid_header",
            request(headers = linkedMapOf("content-length" to "2", "Content-Length" to "2")),
        )
        assertValidationFailure("invalid_timeout", request(timeoutMs = -1))
        assertValidationFailure(
            "invalid_proxy",
            request(proxy = OpenCodeProxy("socks4", "proxy.test", 1080, null, null)),
        )
        assertValidationFailure(
            "invalid_proxy",
            request(proxy = OpenCodeProxy("http", "proxy.test", 0, null, null)),
        )
        assertValidationFailure(
            "invalid_proxy",
            request(proxy = OpenCodeProxy("http", "proxy.test", 70000, null, null)),
        )
        assertValidationFailure(
            "invalid_proxy",
            request(proxy = OpenCodeProxy("http", "http://proxy.test", 8080, null, null)),
        )
        assertValidationFailure(
            "invalid_proxy",
            request(proxy = OpenCodeProxy("http", "proxy.test", 8080, "user\nname", "password")),
        )
        assertValidationFailure(
            "invalid_proxy",
            request(proxy = OpenCodeProxy("socks5", "proxy.test", 1080, "u".repeat(256), "password")),
        )
        assertValidationFailure(
            "invalid_proxy",
            request(proxy = OpenCodeProxy("socks5", "proxy.test", 1080, "user", "p".repeat(256))),
        )
    }

    @Test
    fun sendsValidatedRequestAndDeliversStatusHeadersAndBody() {
        val captured = java.util.concurrent.atomic.AtomicReference<Triple<String, Map<String, String>, ByteArray>>()
        val server = LocalTlsServer("opencode.p12") { socket ->
            captured.set(readHttpRequest(socket.inputStream))
            socket.writeRaw(
                "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nX-Test: yes\r\nContent-Length: 5\r\n\r\nhello",
            )
        }
        val socket = LocalConnectSocket(server.port)
        val tls = RecordingSslSocketFactory(clientTlsFactoryFor("opencode.p12"))
        val call = FakeCall()
        server.use {
            executeOpenCodeRequest(
                request(
                    headers = linkedMapOf(
                        "Authorization" to "Bearer test-token",
                        "Content-Type" to "application/json",
                        "content-length" to "2",
                        "Accept-Encoding" to "identity",
                    ),
                ),
                call,
                socketFactory = { socket },
                tlsFactory = tls,
            )
            it.await()
        }

        val (line, headers, body) = captured.get()
        assertEquals("POST /inference/v1/chat/completions HTTP/1.1", line)
        assertEquals("opencode.ai", headers["Host"])
        assertEquals("close", headers["Connection"])
        assertEquals("2", headers["Content-Length"])
        assertEquals("Bearer test-token", headers["Authorization"])
        assertEquals("identity", headers["Accept-Encoding"])
        assertFalse(headers.keys.any { it.equals("Proxy-Authorization", true) })
        assertArrayEquals("{}".toByteArray(), body)

        assertEquals(1, call.headers.size)
        val emitted = call.headers.single()
        assertEquals(200, emitted.statusCode)
        assertEquals("OK", emitted.reasonPhrase)
        assertEquals("application/json", emitted.headers["Content-Type"])
        assertEquals("yes", emitted.headers["X-Test"])
        assertEquals("5", emitted.headers["Content-Length"])
        assertEquals(5L, emitted.contentLength)
        assertArrayEquals("hello".toByteArray(), call.bodyBytes)
        assertEquals(1, call.completes)
        assertTrue(call.errors.isEmpty())
        assertEquals(TEST_REQUIRED_CIPHERS, tls.last!!.enabledCipherSuites.toList())
        assertEquals("HTTPS", tls.last!!.sslParameters.endpointIdentificationAlgorithm)
        assertTrue("Owned socket must be closed", socket.closeCalls > 0)
    }

    @Test
    fun skipsInterim100ContinueAndAllowsEmptyGetModelsRequest() {
        val captured = java.util.concurrent.atomic.AtomicReference<Triple<String, Map<String, String>, ByteArray>>()
        val server = LocalTlsServer("opencode.p12") { socket ->
            captured.set(readHttpRequest(socket.inputStream))
            socket.writeRaw(
                "HTTP/1.1 100 Continue\r\nX-Interim: ignored\r\n\r\n" +
                    "HTTP/1.1 201 Created\r\nContent-Length: 0\r\nX-Final: yes\r\n\r\n",
            )
        }
        val call = FakeCall()
        server.use {
            executeOpenCodeRequest(
                request(
                    uri = "https://opencode.ai/inference/v1/models",
                    method = "GET",
                    headers = mapOf("Authorization" to "Bearer models-token"),
                    body = ByteArray(0),
                ),
                call,
                socketFactory = { LocalConnectSocket(server.port) },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }

        val (line, headers, body) = captured.get()
        assertEquals("GET /inference/v1/models HTTP/1.1", line)
        assertEquals("opencode.ai", headers["Host"])
        assertEquals("Bearer models-token", headers["Authorization"])
        assertTrue(body.isEmpty())
        assertEquals(1, call.headers.size)
        val emitted = call.headers.single()
        assertEquals(201, emitted.statusCode)
        assertEquals("Created", emitted.reasonPhrase)
        assertEquals("yes", emitted.headers["X-Final"])
        assertNull(emitted.headers["X-Interim"])
        assertEquals(0L, emitted.contentLength)
        assertTrue(call.bodies.isEmpty())
        assertEquals(1, call.completes)
    }

    @Test
    fun handlesNoBodyStatusAndZeroLengthResponses() {
        val noContent = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw("HTTP/1.1 204 No Content\r\n\r\n")
        }
        val first = FakeCall()
        noContent.use {
            executeOpenCodeRequest(
                request(timeoutMs = 0),
                first,
                socketFactory = { LocalConnectSocket(noContent.port) },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }
        assertEquals(204, first.headers.single().statusCode)
        assertEquals(0L, first.headers.single().contentLength)
        assertTrue(first.bodies.isEmpty())
        assertEquals(1, first.completes)

        val empty = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw("HTTP/1.1 200 OK\r\nContent-Length: 0\r\n\r\n")
        }
        val second = FakeCall()
        empty.use {
            executeOpenCodeRequest(
                request(),
                second,
                socketFactory = { LocalConnectSocket(empty.port) },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }
        assertEquals(0L, second.headers.single().contentLength)
        assertTrue(second.bodies.isEmpty())
        assertEquals(1, second.completes)
    }

    @Test
    fun decodesChunkedBodyWithExtensionsAndTrailers() {
        val server = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw(
                "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\nContent-Type: text/event-stream\r\n\r\n" +
                    "5;ext=foo\r\nhello\r\n" +
                    "6;bar=\"quoted;value\"\r\n world\r\n" +
                    "0\r\nX-Trailer: ignored\r\nX-Second: yes\r\n\r\n",
            )
        }
        val call = FakeCall()
        server.use {
            executeOpenCodeRequest(
                request(),
                call,
                socketFactory = { LocalConnectSocket(server.port) },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }
        assertEquals(1, call.headers.size)
        assertNull(call.headers.single().contentLength)
        assertEquals("chunked", call.headers.single().headers["Transfer-Encoding"])
        assertArrayEquals("hello world".toByteArray(), call.bodyBytes)
        assertEquals(1, call.completes)
        assertTrue(call.errors.isEmpty())
    }

    @Test
    fun decodesConnectionCloseDelimitedBody() {
        val server = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw("HTTP/1.0 200 OK\r\nContent-Type: text/plain\r\n\r\nclose-body")
        }
        val call = FakeCall()
        server.use {
            executeOpenCodeRequest(
                request(),
                call,
                socketFactory = { LocalConnectSocket(server.port) },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }
        assertNull(call.headers.single().contentLength)
        assertArrayEquals("close-body".toByteArray(), call.bodyBytes)
        assertEquals(1, call.completes)
        assertTrue(call.errors.isEmpty())
    }

    @Test
    fun decodesGzipAndDeflateBodiesAndExposesUnknownDecodedLength() {
        val gzipPlain = "data: {\"choices\":[{\"delta\":{\"content\":\"hi\"}}]}\n\ndata: [DONE]\n\n".toByteArray()
        val gzipWire = ByteArrayOutputStream().also { out ->
            GZIPOutputStream(out).use { it.write(gzipPlain) }
        }.toByteArray()
        val gzipServer = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw(
                "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nContent-Encoding: gzip\r\n" +
                    "Content-Length: ${gzipWire.size}\r\n\r\n",
            )
            socket.writeRaw(gzipWire)
        }
        val gzipCall = FakeCall()
        gzipServer.use {
            executeOpenCodeRequest(
                request(),
                gzipCall,
                socketFactory = { LocalConnectSocket(gzipServer.port) },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }
        val gzipHeaders = gzipCall.headers.single()
        assertEquals("gzip", gzipHeaders.headers["Content-Encoding"])
        assertEquals("${gzipWire.size}", gzipHeaders.headers["Content-Length"])
        assertNull(gzipHeaders.contentLength)
        assertArrayEquals(gzipPlain, gzipCall.bodyBytes)
        assertEquals(1, gzipCall.completes)
        assertTrue(gzipCall.errors.isEmpty())

        val deflatePlain = "{\"error\":\"rate limited\"}".toByteArray()
        val deflateWire = ByteArrayOutputStream().also { out ->
            DeflaterOutputStream(out).use { it.write(deflatePlain) }
        }.toByteArray()
        val deflateServer = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw(
                "HTTP/1.1 429 Too Many Requests\r\nContent-Type: application/json\r\nContent-Encoding: deflate\r\n" +
                    "Content-Length: ${deflateWire.size}\r\n\r\n",
            )
            socket.writeRaw(deflateWire)
        }
        val deflateCall = FakeCall()
        deflateServer.use {
            executeOpenCodeRequest(
                request(),
                deflateCall,
                socketFactory = { LocalConnectSocket(deflateServer.port) },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }
        val deflateHeaders = deflateCall.headers.single()
        assertEquals(429, deflateHeaders.statusCode)
        assertEquals("Too Many Requests", deflateHeaders.reasonPhrase)
        assertNull(deflateHeaders.contentLength)
        assertArrayEquals(deflatePlain, deflateCall.bodyBytes)
        assertEquals(1, deflateCall.completes)
    }

    private fun expectResponseFailure(
        rawResponse: ByteArray,
        expectedCode: String,
        expectHeaders: Boolean,
        expectedContentLength: Long? = null,
    ): FakeCall {
        val server = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw(rawResponse)
        }
        val call = FakeCall()
        server.use {
            executeOpenCodeRequest(
                request(timeoutMs = 2000),
                call,
                socketFactory = { LocalConnectSocket(server.port) },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }
        assertEquals("Expected one error event, got ${call.events}", 1, call.errors.size)
        assertEquals(expectedCode, call.errors.single().code)
        assertEquals(0, call.completes)
        if (expectHeaders) {
            assertEquals(1, call.headers.size)
            assertEquals(expectedContentLength, call.headers.single().contentLength)
        } else {
            assertTrue("No headers expected: ${call.headers}", call.headers.isEmpty())
            assertTrue(call.bodies.isEmpty())
        }
        return call
    }

    @Test
    fun rejectsConflictingAndMalformedFraming() {
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nContent-Length: 3\r\nTransfer-Encoding: chunked\r\n\r\n0\r\n\r\n".toByteArray(),
            "framing_conflict",
            expectHeaders = false,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nContent-Length: 3\r\nContent-Length: 4\r\n\r\nabc".toByteArray(),
            "content_length_conflict",
            expectHeaders = false,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nContent-Length: nope\r\n\r\nabc".toByteArray(),
            "invalid_content_length",
            expectHeaders = false,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nTransfer-Encoding: gzip\r\n\r\nabc".toByteArray(),
            "unsupported_framing",
            expectHeaders = false,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nContent-Length: 10\r\n\r\nabc".toByteArray(),
            "truncated_body",
            expectHeaders = true,
            expectedContentLength = 10L,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\nzz\r\n".toByteArray(),
            "malformed_chunk",
            expectHeaders = true,
            expectedContentLength = null,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n3\r\nabcX\r\n0\r\n\r\n".toByteArray(),
            "malformed_chunk",
            expectHeaders = true,
            expectedContentLength = null,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n5\r\nabc".toByteArray(),
            "truncated_body",
            expectHeaders = true,
            expectedContentLength = null,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n3\r\nabc\r\n".toByteArray(),
            "truncated_body",
            expectHeaders = true,
            expectedContentLength = null,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\nFFFFFFFFFFFFFFFFF\r\n".toByteArray(),
            "malformed_chunk",
            expectHeaders = true,
            expectedContentLength = null,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nX-Test: a\r\n folded\r\nContent-Length: 0\r\n\r\n".toByteArray(),
            "malformed_response",
            expectHeaders = false,
        )
        expectResponseFailure(
            "NOTHTTP\r\n\r\n".toByteArray(),
            "malformed_response",
            expectHeaders = false,
        )
    }

    @Test
    fun failsUnsupportedAndCorruptCompressedBodiesAfterHeaders() {
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nContent-Encoding: br\r\nContent-Length: 3\r\n\r\nabc".toByteArray(),
            "unsupported_encoding",
            expectHeaders = true,
            expectedContentLength = null,
        )
        expectResponseFailure(
            "HTTP/1.1 200 OK\r\nContent-Encoding: gzip\r\nContent-Length: 5\r\n\r\nabcde".toByteArray(),
            "decode_failed",
            expectHeaders = true,
            expectedContentLength = null,
        )
        val fullGzip = ByteArrayOutputStream().also { out ->
            GZIPOutputStream(out).use { it.write("a longer gzip body to truncate".toByteArray()) }
        }.toByteArray()
        val truncated = fullGzip.copyOf(fullGzip.size / 2)
        expectResponseFailure(
            ("HTTP/1.1 200 OK\r\nContent-Encoding: gzip\r\nContent-Length: ${truncated.size}\r\n\r\n")
                .toByteArray() + truncated,
            "truncated_body",
            expectHeaders = true,
            expectedContentLength = null,
        )
    }

    @Test
    fun returnsRedirectWithoutFollowingOrReplayingCredentials() {
        val connections = AtomicInteger()
        val server = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw(
                "HTTP/1.1 302 Found\r\nLocation: https://evil.test/steal\r\nContent-Length: 2\r\n\r\nno",
            )
        }
        val call = FakeCall()
        server.use {
            executeOpenCodeRequest(
                request(),
                call,
                socketFactory = {
                    connections.incrementAndGet()
                    LocalConnectSocket(server.port)
                },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }
        assertEquals(1, connections.get())
        assertEquals(302, call.headers.single().statusCode)
        assertEquals("https://evil.test/steal", call.headers.single().headers["Location"])
        assertArrayEquals("no".toByteArray(), call.bodyBytes)
        assertEquals(1, call.completes)
        assertTrue(call.errors.isEmpty())
    }

    @Test
    fun failsExplicitlyWhenRequiredCipherSuitesAreUnsupported() {
        val server = LocalTlsServer("opencode.p12") { socket -> socket.startHandshake() }
        val call = FakeCall()
        server.use {
            executeOpenCodeRequest(
                request(timeoutMs = 1000),
                call,
                socketFactory = { LocalConnectSocket(server.port) },
                tlsFactory = UnsupportedCipherSslSocketFactory(),
            )
        }
        assertEquals(1, call.errors.size)
        assertEquals("tls_unsupported", call.errors.single().code)
        assertTrue(call.headers.isEmpty())
        assertEquals(0, call.completes)
    }

    @Test
    fun rejectsUntrustedCertificateChain() {
        val server = LocalTlsServer("opencode.p12") { socket -> socket.startHandshake() }
        val call = FakeCall()
        server.use {
            executeOpenCodeRequest(
                request(timeoutMs = 2000),
                call,
                socketFactory = { LocalConnectSocket(server.port) },
                tlsFactory = clientTlsFactoryFor("wrong.p12"),
            )
        }
        assertEquals(1, call.errors.size)
        assertEquals("tls_failed", call.errors.single().code)
        assertTrue(call.headers.isEmpty())
        assertTrue(call.bodies.isEmpty())
        assertEquals(0, call.completes)
    }

    @Test
    fun rejectsTrustedCertificateForWrongHost() {
        val server = LocalTlsServer("wrong.p12") { socket -> socket.startHandshake() }
        val call = FakeCall()
        server.use {
            executeOpenCodeRequest(
                request(timeoutMs = 2000),
                call,
                socketFactory = { LocalConnectSocket(server.port) },
                tlsFactory = clientTlsFactoryFor("wrong.p12"),
            )
        }
        assertEquals(1, call.errors.size)
        assertEquals("tls_failed", call.errors.single().code)
        assertTrue(call.headers.isEmpty())
        assertTrue(call.bodies.isEmpty())
        assertEquals(0, call.completes)
    }

    @Test
    fun timeoutAppliesToReadOperationsAndFailsBeforeHeaders() {
        val server = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            Thread.sleep(1500)
        }
        val call = FakeCall()
        val started = System.nanoTime()
        server.use {
            executeOpenCodeRequest(
                request(timeoutMs = 150),
                call,
                socketFactory = { LocalConnectSocket(server.port) },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
        }
        val elapsedMs = (System.nanoTime() - started) / 1_000_000
        assertEquals(1, call.errors.size)
        assertEquals("timeout", call.errors.single().code)
        assertTrue("Should fail quickly, took ${elapsedMs}ms", elapsedMs < 1200)
        assertTrue(call.headers.isEmpty())
        assertEquals(0, call.completes)
    }

    @Test
    fun cancellationDuringBodyDemandStopsWithoutTerminalEvent() {
        val server = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw("HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\nhello")
        }
        val call = FakeCall()
        call.onBody = { call.cancel() }
        val socket = LocalConnectSocket(server.port)
        server.use {
            executeOpenCodeRequest(
                request(),
                call,
                socketFactory = { socket },
                tlsFactory = clientTlsFactoryFor("opencode.p12"),
            )
            it.await()
        }
        assertTrue(call.cancelled)
        assertEquals(1, call.headers.size)
        assertArrayEquals("hello".toByteArray(), call.bodyBytes)
        assertEquals(0, call.completes)
        assertTrue("Cancellation must not emit a failure event", call.errors.isEmpty())
        assertTrue(socket.closeCalls > 0)
    }
}
