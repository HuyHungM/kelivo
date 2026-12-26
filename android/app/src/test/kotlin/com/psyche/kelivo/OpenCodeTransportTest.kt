package com.psyche.kelivo

import android.os.Looper
import java.net.Socket
import java.util.Base64
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicReference
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [28], manifest = Config.NONE)
class OpenCodeTransportTest {
    private fun pump() {
        shadowOf(Looper.getMainLooper()).idle()
    }

    private fun awaitUntil(
        description: String,
        timeoutMs: Long = 5000,
        condition: () -> Boolean,
    ) {
        val deadline = System.currentTimeMillis() + timeoutMs
        while (true) {
            pump()
            if (condition()) return
            if (System.currentTimeMillis() >= deadline) {
                throw AssertionError("Timed out waiting for $description")
            }
            Thread.sleep(5)
        }
    }

    private fun autoAcknowledge(messenger: FakeMessenger): AtomicInteger {
        val acks = AtomicInteger()
        messenger.onEvent = { call ->
            if (call.method == "body") {
                @Suppress("UNCHECKED_CAST")
                val args = call.arguments as Map<String, Any?>
                acks.incrementAndGet()
                val reply = messenger.call(
                    "ack",
                    mapOf("id" to args["id"], "sequence" to args["sequence"]),
                )
                assertNull(reply.error)
            }
        }
        return acks
    }

    private fun alteredArgs(
        base: Map<String, Any?> = defaultStartArgs(),
        mutate: (MutableMap<String, Any?>) -> Unit,
    ): Map<String, Any?> = LinkedHashMap(base).also(mutate)

    @Test
    fun rejectsInvalidStartArgumentsBeforeRegisteringOrStartingWork() {
        val messenger = FakeMessenger()
        val opened = AtomicInteger()
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = {
                opened.incrementAndGet()
                throw AssertionError("Invalid start must not open a socket")
            },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
            worker = { throw AssertionError("Invalid start must not schedule a worker") },
        )
        assertEquals("kelivo/opencode_free", messenger.channelName)

        val cases = listOf(
            alteredArgs { it["id"] = "" } to "invalid_request",
            alteredArgs { it.remove("url") } to "invalid_request",
            alteredArgs { it["url"] = 42 } to "invalid_request",
            alteredArgs { it["url"] = "http://opencode.ai/inference/v1/chat/completions" } to "invalid_url",
            alteredArgs { it["url"] = "https://evil.test/inference/v1/chat/completions" } to "invalid_url",
            alteredArgs { it["url"] = "https://opencode.ai:8443/inference/v1/chat/completions" } to "invalid_url",
            alteredArgs { it["url"] = "https://user@opencode.ai/inference/v1/chat/completions" } to "invalid_url",
            alteredArgs { it["url"] = "https://opencode.ai/inference/v1/chat/completions#x" } to "invalid_url",
            alteredArgs { it["method"] = "DELETE" } to "invalid_method",
            alteredArgs { it["method"] = "GET" } to "invalid_endpoint",
            alteredArgs { it["headers"] = mapOf("X-Test" to 1) } to "invalid_header",
            alteredArgs { it["headers"] = mapOf("X-Test" to "a\nb") } to "invalid_header",
            alteredArgs { it["headers"] = mapOf("Host" to "opencode.ai") } to "invalid_header",
            alteredArgs { it["headers"] = mapOf("Transfer-Encoding" to "chunked") } to "invalid_header",
            alteredArgs { it["headers"] = mapOf("content-length" to "9") } to "invalid_header",
            alteredArgs { it["body"] = "not-bytes" } to "invalid_request",
            alteredArgs { it["timeoutMs"] = -1 } to "invalid_timeout",
            alteredArgs { it["timeoutMs"] = "5000" } to "invalid_request",
            alteredArgs { it["proxy"] = "proxy.test:8080" } to "invalid_proxy",
            alteredArgs { it["proxy"] = mapOf("type" to "socks4", "host" to "proxy.test", "port" to 1080) } to "invalid_proxy",
            alteredArgs { it["proxy"] = mapOf("type" to "http", "host" to "http://proxy.test", "port" to 8080) } to "invalid_proxy",
            alteredArgs { it["proxy"] = mapOf("type" to "http", "host" to "proxy.test", "port" to 0) } to "invalid_proxy",
            alteredArgs { it["proxy"] = mapOf("type" to "http", "host" to "proxy.test", "port" to "8080") } to "invalid_proxy",
            alteredArgs {
                it["proxy"] = mapOf(
                    "type" to "http",
                    "host" to "proxy.test",
                    "port" to 8080,
                    "username" to "bad\nuser",
                    "password" to "pass",
                )
            } to "invalid_proxy",
            alteredArgs {
                it["proxy"] = mapOf(
                    "type" to "socks5",
                    "host" to "proxy.test",
                    "port" to 1080,
                    "username" to "u".repeat(256),
                    "password" to "pass",
                )
            } to "invalid_proxy",
        )

        for ((args, expectedCode) in cases) {
            val reply = messenger.call("start", args)
            assertNotNull("Expected error for $args", reply.error)
            assertEquals("Unexpected code for $args", expectedCode, reply.error!!.code)
        }
        assertEquals(0, transport.activeRequestCount)
        assertEquals(0, opened.get())
        assertTrue(messenger.events.isEmpty())
    }

    @Test
    fun rejectsDuplicateActiveIdsAndValidatesTheWholeRequestBeforeRegistering() {
        val messenger = FakeMessenger()
        var captured: Runnable? = null
        val opened = AtomicInteger()
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = {
                opened.incrementAndGet()
                throw AssertionError("No I/O before worker starts")
            },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
            worker = { captured = it },
        )

        val first = messenger.call("start", defaultStartArgs(id = "req-duplicate"))
        assertNull(first.error)
        assertEquals(mapOf("id" to "req-duplicate"), first.value)
        assertEquals(1, transport.activeRequestCount)
        assertEquals(0, opened.get())
        assertTrue(messenger.events.isEmpty())

        val duplicate = messenger.call("start", defaultStartArgs(id = "req-duplicate"))
        assertNotNull(duplicate.error)
        assertEquals("duplicate_request", duplicate.error!!.code)
        assertEquals(1, transport.activeRequestCount)

        val invalidWithSameId = messenger.call(
            "start",
            alteredArgs(defaultStartArgs(id = "req-duplicate")) { it["url"] = "https://evil.test/x" },
        )
        assertEquals("invalid_url", invalidWithSameId.error?.code)
        assertEquals(1, transport.activeRequestCount)
        assertNotNull(captured)
        assertEquals(0, opened.get())
    }

    @Test
    fun deliversBridgeEventsInOrderOnPlatformThreadAndCleansUpAfterEnd() {
        val captured = AtomicReference<Triple<String, Map<String, String>, ByteArray>>()
        val server = LocalTlsServer("opencode.p12") { socket ->
            captured.set(readHttpRequest(socket.inputStream))
            socket.writeRaw(
                "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nContent-Length: 2\r\n\r\nok",
            )
        }
        val messenger = FakeMessenger()
        val acks = autoAcknowledge(messenger)
        var capturedWorker: Runnable? = null
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = { LocalConnectSocket(server.port) },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
            worker = { capturedWorker = it },
        )
        server.use {
            val reply = messenger.call(
                "start",
                defaultStartArgs(
                    id = "req-events",
                    headers = linkedMapOf(
                        "Authorization" to "Bearer token",
                        "Content-Type" to "application/json",
                        "User-Agent" to "Kelivo",
                        "content-length" to "2",
                    ),
                ),
            )
            assertNull(reply.error)
            assertEquals(mapOf("id" to "req-events"), reply.value)
            assertTrue(messenger.events.isEmpty())
            assertEquals(1, transport.activeRequestCount)

            capturedWorker!!.run()
            awaitUntil("end event") { messenger.events.any { it.method == "end" } }
            it.await()

            assertEquals(0, transport.activeRequestCount)
            assertEquals(0, messenger.sendsOffMainThread)

            val (line, headers, body) = captured.get()
            assertEquals("POST /inference/v1/chat/completions HTTP/1.1", line)
            assertEquals("opencode.ai", headers["Host"])
            assertEquals("close", headers["Connection"])
            assertEquals("Bearer token", headers["Authorization"])
            assertEquals("Kelivo", headers["User-Agent"])
            assertArrayEquals("{}".toByteArray(), body)

            val methods = messenger.eventMethods()
            assertEquals("dispatched", methods.first())
            assertEquals("headers", methods[1])
            assertTrue(methods.contains("body"))
            assertEquals("end", methods.last())
            assertEquals(1, methods.count { it == "end" })
            assertEquals(1, methods.count { it == "headers" })
            assertEquals(1, acks.get())

            val headersArgs = messenger.eventArgs(1)
            assertEquals("req-events", headersArgs["id"])
            assertEquals(200, headersArgs["statusCode"])
            assertEquals("OK", headersArgs["reasonPhrase"])
            assertEquals(2L, headersArgs["contentLength"])
            @Suppress("UNCHECKED_CAST")
            val responseHeaders = headersArgs["headers"] as Map<String, String>
            assertEquals("text/event-stream", responseHeaders["Content-Type"])

            val bodyArgs = messenger.eventArgs(methods.indexOf("body"))
            assertEquals("req-events", bodyArgs["id"])
            assertArrayEquals("ok".toByteArray(), bodyArgs["bytes"] as ByteArray)
            assertTrue((bodyArgs["sequence"] as Number).toLong() == 0L)
        }
    }

    @Test
    fun cancelBeforeWorkerStartsUsesNoSocketsAndSuppressesDispatched() {
        val messenger = FakeMessenger()
        var captured: Runnable? = null
        val opened = AtomicInteger()
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = {
                opened.incrementAndGet()
                throw AssertionError("Cancelled request must not create a socket")
            },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
            worker = { captured = it },
        )
        val reply = messenger.call("start", defaultStartArgs(id = "req-cancel-early"))
        assertNull(reply.error)
        assertEquals(1, transport.activeRequestCount)

        val cancel = messenger.call("cancel", mapOf("id" to "req-cancel-early"))
        assertNull(cancel.error)
        assertEquals(0, transport.activeRequestCount)
        assertEquals(0, opened.get())

        captured!!.run()
        pump()
        Thread.sleep(50)
        pump()
        assertEquals(0, opened.get())
        assertEquals(0, transport.activeRequestCount)
        assertTrue("Cancelled request must emit no events: ${messenger.events}", messenger.events.isEmpty())

        val duplicate = messenger.call("cancel", mapOf("id" to "req-cancel-early"))
        assertNull(duplicate.error)
        val staleAck = messenger.call("ack", mapOf("id" to "req-cancel-early", "sequence" to 0L))
        assertNull(staleAck.error)
    }

    @Test
    fun cancelDuringConnectClosesOwnedSocketAndEmitsNoTerminalEvent() {
        val messenger = FakeMessenger()
        val blocking = BlockingConnectSocket()
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = { blocking },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
        )
        val start = messenger.call("start", defaultStartArgs(id = "req-cancel-connect"))
        assertNull(start.error)
        assertTrue(
            "Connect should begin",
            blocking.connectStarted.await(3, java.util.concurrent.TimeUnit.SECONDS),
        )
        awaitUntil("dispatched event") { messenger.events.any { it.method == "dispatched" } }
        assertEquals(1, transport.activeRequestCount)

        val cancel = messenger.call("cancel", mapOf("id" to "req-cancel-connect"))
        assertNull(cancel.error)
        awaitUntil("socket close") { blocking.closeCalls > 0 }
        assertEquals(0, transport.activeRequestCount)

        Thread.sleep(80)
        pump()
        assertEquals("dispatched", messenger.eventMethods().single())
        assertEquals(0, transport.activeRequestCount)
    }

    @Test
    fun cancelDuringTlsHandshakeClosesSocketWithoutEvents() {
        val stall = StallingTcpServer()
        val messenger = FakeMessenger()
        val sockets = ArrayList<LocalConnectSocket>()
        val recording = RecordingSslSocketFactory(clientTlsFactoryFor("opencode.p12"))
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = {
                LocalConnectSocket(stall.port).also { sockets += it }
            },
            tlsFactory = recording,
        )
        stall.use {
            val start = messenger.call("start", defaultStartArgs(id = "req-cancel-tls"))
            assertNull(start.error)
            awaitUntil("tls socket creation") { recording.last != null }
            assertTrue(stall.accepted.await(3, java.util.concurrent.TimeUnit.SECONDS))
            awaitUntil("dispatched event") { messenger.events.any { it.method == "dispatched" } }
            // Give the worker time to enter startHandshake() and block on the stalled peer.
            Thread.sleep(60)
            pump()
            assertEquals(1, transport.activeRequestCount)

            val cancel = messenger.call("cancel", mapOf("id" to "req-cancel-tls"))
            assertNull(cancel.error)
            awaitUntil("socket close") { sockets.isNotEmpty() && sockets.first().closeCalls > 0 }
            assertEquals(0, transport.activeRequestCount)

            Thread.sleep(80)
            pump()
            assertEquals(listOf("dispatched"), messenger.eventMethods())
            assertEquals(0, transport.activeRequestCount)
        }
    }

    @Test
    fun holdsAtMostOneUnacknowledgedChunkAndIgnoresStaleOrOutOfOrderAcks() {
        val payload = ByteArray(40000) { (it % 251).toByte() }
        val server = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw(
                "HTTP/1.1 200 OK\r\nContent-Type: application/octet-stream\r\n" +
                    "Content-Length: ${payload.size}\r\n\r\n",
            )
            socket.writeRaw(payload)
        }
        val messenger = FakeMessenger()
        val sockets = ArrayList<LocalConnectSocket>()
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = { LocalConnectSocket(server.port).also { sockets += it } },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
        )
        server.use {
            val start = messenger.call("start", defaultStartArgs(id = "req-ack"))
            assertNull(start.error)
            awaitUntil("first body chunk") {
                messenger.events.count { it.method == "body" } == 1
            }
            val firstBody = messenger.events.first { it.method == "body" }
            val firstArgs = firstBody.arguments as Map<*, *>
            assertEquals("req-ack", firstArgs["id"])
            val firstSequence = (firstArgs["sequence"] as Number).toLong()
            assertEquals(0L, firstSequence)
            val firstBytes = firstArgs["bytes"] as ByteArray
            assertTrue(firstBytes.size in 1..16384)
            assertEquals(1, transport.activeRequestCount)

            // No second chunk while the first is unacknowledged.
            Thread.sleep(80)
            pump()
            assertEquals(1, messenger.events.count { it.method == "body" })

            // Stale, duplicate, and future acknowledgements must not advance demand.
            for (badSequence in listOf(-1L, 1L, 5L, 99L)) {
                val ack = messenger.call(
                    "ack",
                    mapOf("id" to "req-ack", "sequence" to badSequence),
                )
                assertNull(ack.error)
            }
            Thread.sleep(80)
            pump()
            assertEquals(1, messenger.events.count { it.method == "body" })
            assertEquals(1, transport.activeRequestCount)

            val acknowledged = HashSet<Long>()
            val chunks = ArrayList<ByteArray>()
            val sequences = ArrayList<Long>()
            while (messenger.events.none { it.method == "end" }) {
                val bodies = messenger.events.filter { it.method == "body" }
                for (event in bodies) {
                    val args = event.arguments as Map<*, *>
                    val sequence = (args["sequence"] as Number).toLong()
                    if (acknowledged.add(sequence)) {
                        sequences += sequence
                        chunks += args["bytes"] as ByteArray
                        val ack = messenger.call(
                            "ack",
                            mapOf("id" to "req-ack", "sequence" to sequence),
                        )
                        assertNull(ack.error)
                    }
                }
                awaitUntil("next body or end", timeoutMs = 1000) {
                    messenger.events.any { it.method == "end" } ||
                        messenger.events.count { it.method == "body" } > acknowledged.size
                }
            }
            awaitUntil("cleanup after end") { transport.activeRequestCount == 0 }
            it.await()

            assertEquals((0 until sequences.size).map { it.toLong() }, sequences)
            assertTrue("Expected multiple chunks, got ${sequences.size}", sequences.size >= 3)
            assertTrue(chunks.all { it.isNotEmpty() && it.size <= 16384 })
            assertArrayEquals(payload, chunks.fold(ByteArray(0)) { acc, bytes -> acc + bytes })
            assertEquals(1, messenger.events.count { it.method == "end" })
            assertTrue(messenger.events.none { it.method == "error" })
            assertEquals(0, messenger.sendsOffMainThread)
            assertTrue(sockets.first().closeCalls > 0)

            val late = messenger.call("ack", mapOf("id" to "req-ack", "sequence" to sequences.size.toLong()))
            assertNull(late.error)
        }
    }

    @Test
    fun cancelWhileWaitingForAckClosesSocketAndStopsBodyEvents() {
        val payload = ByteArray(20000) { 7 }
        val server = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw(
                "HTTP/1.1 200 OK\r\nContent-Length: ${payload.size}\r\n\r\n",
            )
            socket.writeRaw(payload)
        }
        val messenger = FakeMessenger()
        val sockets = ArrayList<LocalConnectSocket>()
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = { LocalConnectSocket(server.port).also { sockets += it } },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
        )
        server.use {
            val start = messenger.call("start", defaultStartArgs(id = "req-cancel-ack"))
            assertNull(start.error)
            awaitUntil("first body chunk") {
                messenger.events.count { it.method == "body" } == 1
            }
            assertEquals(1, transport.activeRequestCount)

            val cancel = messenger.call("cancel", mapOf("id" to "req-cancel-ack"))
            assertNull(cancel.error)
            assertEquals(0, transport.activeRequestCount)
            awaitUntil("socket close") { sockets.isNotEmpty() && sockets.first().closeCalls > 0 }

            Thread.sleep(100)
            pump()
            val methods = messenger.eventMethods()
            assertEquals("dispatched", methods[0])
            assertEquals("headers", methods[1])
            assertEquals(listOf("dispatched", "headers", "body"), methods)
            assertEquals(0, transport.activeRequestCount)
            assertEquals(0, messenger.sendsOffMainThread)

            val staleAck = messenger.call("ack", mapOf("id" to "req-cancel-ack", "sequence" to 0L))
            assertNull(staleAck.error)
            pump()
            assertEquals(listOf("dispatched", "headers", "body"), messenger.eventMethods())
        }
    }

    @Test
    fun proxyRequestFlowsThroughChannelWithoutExposingCredentialsToOrigin() {
        val originRequests = CopyOnWriteArrayList<Triple<String, Map<String, String>, ByteArray>>()
        val origin = LocalTlsServer("opencode.p12") { socket ->
            val captured = readHttpRequest(socket.inputStream)
            originRequests += captured
            socket.writeRaw("HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok")
        }
        val connectRecords = CopyOnWriteArrayList<ConnectRecord>()
        val proxy = OneShotServer { socket ->
            serveHttpConnect(
                socket,
                origin.port,
                connectRecords,
                "HTTP/1.1 200 Connection Established\r\n\r\n",
            )
        }
        val messenger = FakeMessenger()
        val acks = autoAcknowledge(messenger)
        val sockets = TrackingSockets()
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = { sockets.create() },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
        )
        origin.use {
            proxy.use {
                val start = messenger.call(
                    "start",
                    defaultStartArgs(
                        id = "req-proxy",
                        proxy = mapOf(
                            "type" to "http",
                            "host" to "127.0.0.1",
                            "port" to proxy.port,
                            "username" to "user name",
                            "password" to " secret ",
                        ),
                    ),
                )
                assertNull(start.error)
                awaitUntil("end event") { messenger.events.any { it.method == "end" } }
                proxy.await()
                origin.await()
                assertEquals(listOf("dispatched", "headers", "body", "end"), messenger.eventMethods())
                val expectedAuth = "Basic " + Base64.getEncoder().encodeToString(
                    "user name: secret ".toByteArray(Charsets.UTF_8),
                )
                assertEquals(expectedAuth, connectRecords.single().headers["Proxy-Authorization"])
                val originHeaders = originRequests.single().second
                assertFalse(originHeaders.keys.any { it.equals("Proxy-Authorization", true) })
                assertTrue(
                    messenger.events.all { event ->
                        val args = event.arguments.toString()
                        !args.contains("secret") && !args.contains("Basic ") && !args.contains("user name")
                    },
                )
                assertEquals(1, acks.get())
                assertEquals(0, sockets.directConnections)
                assertEquals(0, transport.activeRequestCount)
                assertEquals(0, messenger.sendsOffMainThread)
            }
        }
    }

    @Test
    fun errorBeforeHeadersEmitsSingleErrorAndIgnoresLateAck() {
        val server = LocalTlsServer("opencode.p12") { socket ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw("BAD\r\n\r\n")
        }
        val messenger = FakeMessenger()
        val transport = OpenCodeTransport(
            messenger = messenger,
            socketFactory = { LocalConnectSocket(server.port) },
            tlsFactory = clientTlsFactoryFor("opencode.p12"),
        )
        server.use {
            val start = messenger.call("start", defaultStartArgs(id = "req-error"))
            assertNull(start.error)
            awaitUntil("error event") { messenger.events.any { it.method == "error" } }
            it.await()
            awaitUntil("cleanup") { transport.activeRequestCount == 0 }
            val methods = messenger.eventMethods()
            assertEquals(listOf("dispatched", "error"), methods)
            val errorArgs = messenger.events.single { it.method == "error" }.arguments as Map<*, *>
            assertEquals("req-error", errorArgs["id"])
            assertEquals("malformed_response", errorArgs["code"])
            assertTrue((errorArgs["message"] as String).isNotEmpty())

            Thread.sleep(60)
            pump()
            val lateAck = messenger.call("ack", mapOf("id" to "req-error", "sequence" to 0L))
            assertNull(lateAck.error)
            val lateCancel = messenger.call("cancel", mapOf("id" to "req-error"))
            assertNull(lateCancel.error)
            pump()
            assertEquals(listOf("dispatched", "error"), messenger.eventMethods())
            assertEquals(0, transport.activeRequestCount)
            assertEquals(0, messenger.sendsOffMainThread)
        }
    }
}
