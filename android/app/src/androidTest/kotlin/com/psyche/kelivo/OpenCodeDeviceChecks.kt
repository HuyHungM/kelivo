package com.psyche.kelivo

import android.app.Instrumentation
import android.os.Build
import android.os.Bundle
import android.os.Looper
import android.util.Base64
import android.util.Log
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
import java.net.URI
import java.nio.ByteBuffer
import java.security.KeyStore
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import javax.net.ssl.KeyManagerFactory
import javax.net.ssl.SSLContext
import javax.net.ssl.SSLServerSocket
import javax.net.ssl.SSLSocket
import javax.net.ssl.SSLSocketFactory
import javax.net.ssl.TrustManagerFactory

/** Test-APK-only native checks. No channel argument can select these local fixtures. */
class OpenCodeDeviceChecks : Instrumentation() {
    private val results = Bundle()
    private val failures = CopyOnWriteArrayList<String>()
    private val handshakes = CopyOnWriteArrayList<String>()
    private val sockets = CopyOnWriteArrayList<Socket>()
    private val workers = CopyOnWriteArrayList<Thread>()
    private val transports = CopyOnWriteArrayList<OpenCodeTransport>()
    private val calls = CopyOnWriteArrayList<DeviceCall>()
    private val requestIds = AtomicInteger()
    private var namedChecks = 0
    private var passedChecks = 0

    override fun onCreate(arguments: Bundle?) {
        super.onCreate(arguments)
        start()
    }

    override fun onStart() {
        super.onStart()
        try {
            Thread(::runSuite, "opencode-device-checks").start()
        } catch (error: Throwable) {
            finish(1, Bundle().apply { putString("status", "FAIL: ${error.message}") })
        }
    }

    private fun runSuite() {
        try {
            check("direct_egress_client_hello_and_authentication", ::directEgressAndHandshake)
            check("wrong_host_certificate_is_rejected") { expectTlsFailure("wrong.p12", "wrong.p12") }
            check("untrusted_certificate_chain_is_rejected") { expectTlsFailure("opencode.p12", "wrong.p12") }
            check("http_connect_egress_with_and_without_authentication") {
                httpProxyVariant(https = false, authenticated = false)
                httpProxyVariant(https = false, authenticated = true)
            }
            check("https_connect_egress_with_and_without_authentication") {
                httpProxyVariant(https = true, authenticated = false)
                httpProxyVariant(https = true, authenticated = true)
            }
            check("socks5_egress_with_and_without_authentication") {
                socksProxyVariant(authenticated = false)
                socksProxyVariant(authenticated = true)
            }
            check("proxy_rejection_never_falls_back_to_direct_egress", ::proxyRejectionHasNoFallback)
            check("streamed_two_round_responses", ::streamedTwoRounds)
            check("cancellation_before_worker_start", ::cancelBeforeWorker)
            check("cancellation_during_connect", ::cancelDuringConnect)
            check("cancellation_during_proxy_negotiation", ::cancelDuringProxy)
            check("cancellation_during_tls_handshake", ::cancelDuringTls)
            check("cancellation_during_request_write", ::cancelDuringRequestWrite)
            check("cancellation_before_response_headers", ::cancelBeforeResponseHeaders)
            check("cancellation_after_response_headers", ::cancelAfterResponseHeaders)
            check("cancellation_while_body_ack_is_pending", ::cancelDuringBodyAck)
            check("zero_retained_request_socket_worker_ownership", ::assertDrained)
        } catch (error: Throwable) {
            failures += "suite: ${error.javaClass.simpleName}: ${error.message}"
        } finally {
            if (namedChecks == 0) failures += "No named checks ran"
            val status = if (failures.isEmpty() && namedChecks > 0) "PASS" else "FAIL"
            results.putString("status", status)
            results.putInt("namedCheckCount", namedChecks)
            results.putInt("passedCount", passedChecks)
            results.putInt("failedCount", namedChecks - passedChecks + failures.count { it.startsWith("suite:") })
            results.putString("device", "${Build.MANUFACTURER} ${Build.MODEL}")
            results.putInt("api", Build.VERSION.SDK_INT)
            results.putString("handshake", handshakes.joinToString("; "))
            results.putString("failures", failures.joinToString("\n"))
            Log.i(TAG, "OpenCode device checks $status: $passedChecks/$namedChecks; $handshakes")
            finish(if (status == "PASS") 0 else 1, results)
        }
    }

    private fun check(name: String, block: () -> Unit) {
        namedChecks += 1
        try {
            block()
            assertDrained()
            passedChecks += 1
            results.putString("check.$name", "PASS")
            Log.i(TAG, "PASS $name")
        } catch (error: Throwable) {
            val detail = "$name: ${error.javaClass.simpleName}: ${error.message}"
            failures += detail
            results.putString("check.$name", "FAIL ${error.javaClass.simpleName}: ${error.message}")
            Log.e(TAG, "FAIL $detail", error)
        }
    }

    private fun directEgressAndHandshake() {
        val requests = CopyOnWriteArrayList<Triple<String, Map<String, String>, ByteArray>>()
        val server = TlsServer("opencode.p12") { socket, _ ->
            requests += readHttpRequest(socket.inputStream)
            socket.writeRaw("HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok")
        }
        server.use {
            val tls = RecordingTlsFactory(clientTrust("opencode.p12"))
            val call = newCall()
            val raw = LoopbackSocket(server.port).also(::track)
            executeOpenCodeRequest(request(), call, { raw }, tls)
            server.await()
            expectEqual(listOf("opencode.ai:443"), raw.requestedEndpoints, "direct endpoint")
            expectEqual(200, call.headers.single().statusCode, "status")
            expectBytes("ok".toByteArray(), call.bodyBytes(), "body")
            expectEqual("Bearer device-test", requests.single().second["Authorization"], "origin authorization")
            expectEqual(1, call.completes.get(), "completion count")
            expectEqual(0, call.errors.size, "errors")
            val socket = requireNotNull(tls.last) { "No client TLS socket was created" }
            expectEqual(OPENCODE_REQUIRED_CIPHER_SUITES, socket.enabledCipherSuites.toList(), "ClientHello cipher configuration")
            expectEqual(setOf("TLSv1.3", "TLSv1.2"), socket.enabledProtocols.toSet(), "ClientHello protocol configuration")
            expectEqual("HTTPS", socket.sslParameters.endpointIdentificationAlgorithm, "endpoint identification")
            val negotiated = server.handshakes.single()
            expect(negotiated.protocol in setOf("TLSv1.3", "TLSv1.2"), "negotiated protocol ${negotiated.protocol}")
            expect(negotiated.cipherSuite in OPENCODE_REQUIRED_CIPHER_SUITES, "negotiated cipher ${negotiated.cipherSuite}")
            expectEqual("opencode.ai", tls.lastHost, "TLS logical hostname")
            handshakes += "api=${Build.VERSION.SDK_INT}, protocol=${negotiated.protocol}, " +
                "cipher=${negotiated.cipherSuite}, peer=${negotiated.peerHost}, configuredSuites=${socket.enabledCipherSuites.size}"
        }
    }

    private fun expectTlsFailure(serverCertificate: String, trustedCertificate: String) {
        val server = TlsServer(serverCertificate) { socket, _ ->
            socket.writeRaw("HTTP/1.1 200 OK\r\nContent-Length: 0\r\n\r\n")
        }
        server.use {
            val call = newCall()
            executeOpenCodeRequest(
                request(timeoutMs = 3000),
                call,
                { LoopbackSocket(server.port).also(::track) },
                clientTrust(trustedCertificate),
            )
            server.await(allowFailure = true)
            expectEqual("tls_failed", call.errors.single().first, "TLS failure code")
            expect(call.headers.isEmpty(), "headers were emitted after failed TLS verification")
            expect(call.bodyBytes().isEmpty(), "body was emitted after failed TLS verification")
            expectEqual(0, call.completes.get(), "completion count")
        }
    }

    private fun httpProxyVariant(https: Boolean, authenticated: Boolean) {
        val originRequests = CopyOnWriteArrayList<Triple<String, Map<String, String>, ByteArray>>()
        val origin = originServer(originRequests)
        val connects = CopyOnWriteArrayList<Pair<String, Map<String, String>>>()
        val username = if (authenticated) "user name" else null
        val password = if (authenticated) " secret " else null
        val proxy: ControlledServer = if (https) {
            TlsServer("proxy.p12") { socket, _ -> serveHttpConnect(socket, origin.port, connects) }
        } else {
            RawServer { socket, _ -> serveHttpConnect(socket, origin.port, connects) }
        }
        origin.use {
            proxy.use {
                val tracker = ProxySockets()
                val call = newCall()
                val trust = if (https) clientTrust("proxy.p12", "opencode.p12") else clientTrust("opencode.p12")
                executeOpenCodeRequest(
                    request(proxy = OpenCodeProxy(if (https) "https" else "http", "127.0.0.1", proxy.port, username, password)),
                    call,
                    { tracker.create().also(::track) },
                    trust,
                )
                proxy.await()
                origin.await()
                expectEqual(200, call.headers.single().statusCode, "proxy status")
                expectBytes("ok".toByteArray(), call.bodyBytes(), "proxy response")
                expectEqual(listOf("127.0.0.1:${proxy.port}"), tracker.endpoints.toList(), "exclusive proxy egress")
                val (line, headers) = connects.single()
                expectEqual("CONNECT opencode.ai:443 HTTP/1.1", line, "CONNECT line")
                val expectedAuth = username?.let {
                    "Basic " + Base64.encodeToString("$it:$password".toByteArray(Charsets.UTF_8), Base64.NO_WRAP)
                }
                expectEqual(expectedAuth, headers["Proxy-Authorization"], "proxy authentication")
                val originHeaders = originRequests.single().second
                expect(originHeaders.keys.none { it.equals("Proxy-Authorization", true) }, "proxy credentials reached origin")
                expect(originHeaders.values.none { it.contains("secret") || it.contains("user name") }, "credential value reached origin")
            }
        }
    }

    private fun socksProxyVariant(authenticated: Boolean) {
        val originRequests = CopyOnWriteArrayList<Triple<String, Map<String, String>, ByteArray>>()
        val origin = originServer(originRequests)
        val records = CopyOnWriteArrayList<SocksRecord>()
        val username = if (authenticated) "üser" else null
        val password = if (authenticated) " secret ü " else null
        val proxy = RawServer { socket, _ -> serveSocks(socket, origin.port, username, password, records) }
        origin.use {
            proxy.use {
                val tracker = ProxySockets()
                val call = newCall()
                executeOpenCodeRequest(
                    request(proxy = OpenCodeProxy("socks5", "127.0.0.1", proxy.port, username, password)),
                    call,
                    { tracker.create().also(::track) },
                    clientTrust("opencode.p12"),
                )
                proxy.await()
                origin.await()
                expectEqual(200, call.headers.single().statusCode, "SOCKS status")
                expectBytes("ok".toByteArray(), call.bodyBytes(), "SOCKS response")
                expectEqual(listOf("127.0.0.1:${proxy.port}"), tracker.endpoints.toList(), "exclusive SOCKS egress")
                val record = records.single()
                expectEqual("opencode.ai", record.host, "SOCKS target host")
                expectEqual(443, record.port, "SOCKS target port")
                expectEqual(if (authenticated) listOf(0, 2) else listOf(0), record.methods, "SOCKS methods")
                expectBytes(username?.toByteArray(Charsets.UTF_8), record.username, "SOCKS username")
                expectBytes(password?.toByteArray(Charsets.UTF_8), record.password, "SOCKS password")
                expect(originRequests.single().second.keys.none { it.equals("Proxy-Authorization", true) }, "SOCKS credentials reached origin")
            }
        }
    }

    private fun proxyRejectionHasNoFallback() {
        val deadPort = ServerSocket(0, 1, InetAddress.getByName("127.0.0.1")).use { it.localPort }
        val deadTracker = ProxySockets()
        val deadCall = newCall()
        executeOpenCodeRequest(
            request(proxy = OpenCodeProxy("http", "127.0.0.1", deadPort, "user", "pass"), timeoutMs = 1000),
            deadCall,
            { deadTracker.create().also(::track) },
            clientTrust("opencode.p12"),
        )
        expectEqual("connection_failed", deadCall.errors.single().first, "unavailable proxy")
        expectEqual(listOf("127.0.0.1:$deadPort"), deadTracker.endpoints.toList(), "no direct retry")

        val httpTracker = ProxySockets()
        val http = RawServer { socket, _ ->
            readUntil(socket.inputStream, "\r\n\r\n")
            socket.writeRaw("HTTP/1.1 407 Proxy Authentication Required\r\nContent-Length: 0\r\n\r\n")
        }
        http.use {
            val call = newCall()
            executeOpenCodeRequest(
                request(proxy = OpenCodeProxy("http", "127.0.0.1", http.port, "user", "bad")),
                call,
                { httpTracker.create().also(::track) },
                clientTrust("opencode.p12"),
            )
            http.await()
            expectEqual("proxy_auth_failed", call.errors.single().first, "HTTP authentication rejection")
            expectEqual(0, httpTracker.directConnections, "HTTP direct fallback")
        }

        val socksTracker = ProxySockets()
        val records = CopyOnWriteArrayList<SocksRecord>()
        val socks = RawServer { socket, _ -> serveSocks(socket, 0, "user", "good", records, rejectAuth = true) }
        socks.use {
            val call = newCall()
            executeOpenCodeRequest(
                request(proxy = OpenCodeProxy("socks5", "127.0.0.1", socks.port, "user", "bad")),
                call,
                { socksTracker.create().also(::track) },
                clientTrust("opencode.p12"),
            )
            socks.await()
            expectEqual("proxy_auth_failed", call.errors.single().first, "SOCKS authentication rejection")
            expectEqual(0, socksTracker.directConnections, "SOCKS direct fallback")
        }
    }

    private fun streamedTwoRounds() {
        val requests = CopyOnWriteArrayList<Triple<String, Map<String, String>, ByteArray>>()
        val first = "data: {\"choices\":[{\"delta\":{\"content\":\"first \"}}]}\n\n" +
            "data: {\"choices\":[{\"delta\":{\"tool_calls\":[{\"index\":0,\"function\":{\"name\":\"read\",\"arguments\":\"{}\"}}]}}]}\n\n" +
            "data: [DONE]\n\n"
        val second = "data: {\"choices\":[{\"delta\":{\"content\":\"second\"}}]}\n\ndata: [DONE]\n\n"
        val server = TlsServer("opencode.p12", connections = 2) { socket, index ->
            requests += readHttpRequest(socket.inputStream)
            val response = if (index == 0) first else second
            socket.writeRaw("HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nTransfer-Encoding: chunked\r\n\r\n")
            val midpoint = response.length / 2
            for (part in listOf(response.substring(0, midpoint), response.substring(midpoint))) {
                val bytes = part.toByteArray(Charsets.UTF_8)
                socket.writeRaw("${bytes.size.toString(16)}\r\n")
                socket.writeRaw(bytes)
                socket.writeRaw("\r\n")
            }
            socket.writeRaw("0\r\n\r\n")
        }
        server.use {
            val messenger = DeviceMessenger()
            val transport = newTransport(
                messenger,
                { LoopbackSocket(server.port).also(::track) },
                clientTrust("opencode.p12"),
            )
            val firstBody = channelToEnd(messenger, "round-1", "{\"round\":1}".toByteArray())
            expectEqual(0, transport.activeRequestCount, "round one retained request")
            val secondBody = channelToEnd(messenger, "round-2", "{\"round\":2}".toByteArray())
            server.await()
            expectEqual(first, firstBody, "first streamed response")
            expectEqual(second, secondBody, "second streamed response")
            expectBytes("{\"round\":1}".toByteArray(), requests[0].third, "round one request")
            expectBytes("{\"round\":2}".toByteArray(), requests[1].third, "round two request")
            val beforeLateEvents = messenger.events.size
            messenger.call("cancel", mapOf("id" to "round-2"))
            messenger.call("ack", mapOf("id" to "round-2", "sequence" to 99L))
            Thread.sleep(50)
            expectEqual(beforeLateEvents, messenger.events.size, "late callback revived a terminal request")
            expectEqual(0, transport.activeRequestCount, "retained channel requests")
            expectEqual(0, messenger.offMainSends.get(), "off-main event delivery")
        }
    }

    private fun cancelBeforeWorker() {
        val messenger = DeviceMessenger()
        var pending: Runnable? = null
        val transport = OpenCodeTransport(
            messenger,
            { throw AssertionError("cancelled worker opened a socket") },
            clientTrust("opencode.p12"),
            { pending = it },
        ).also(transports::add)
        expectEqual(null, messenger.call("start", startArgs("cancel-worker")).error, "start")
        expectEqual(1, transport.activeRequestCount, "reserved request")
        messenger.call("cancel", mapOf("id" to "cancel-worker"))
        expectEqual(0, transport.activeRequestCount, "cancelled request")
        requireNotNull(pending).run()
        Thread.sleep(50)
        expect(messenger.events.isEmpty(), "cancelled worker emitted events")
    }

    private fun cancelDuringConnect() {
        val messenger = DeviceMessenger()
        val blocking = BlockingConnectSocket().also(::track)
        val transport = newTransport(messenger, { blocking }, clientTrust("opencode.p12"))
        messenger.call("start", startArgs("cancel-connect"))
        expect(blocking.started.await(5, TimeUnit.SECONDS), "connect did not start")
        messenger.call("cancel", mapOf("id" to "cancel-connect"))
        awaitUntil("connect worker cancellation") { transport.activeRequestCount == 0 && workers.all { !it.isAlive } }
        expectEqual(listOf("dispatched"), messenger.eventMethods(), "connect cancellation events")
    }

    private fun cancelDuringProxy() {
        val received = CountDownLatch(1)
        val proxy = RawServer { socket, _ ->
            readUntil(socket.inputStream, "\r\n\r\n")
            received.countDown()
            while (socket.inputStream.read() >= 0) {
            }
        }
        proxy.use {
            val messenger = DeviceMessenger()
            val tracker = ProxySockets()
            val transport = newTransport(messenger, { tracker.create().also(::track) }, clientTrust("opencode.p12"))
            messenger.call("start", startArgs("cancel-proxy", OpenCodeProxy("http", "127.0.0.1", proxy.port)))
            expect(received.await(5, TimeUnit.SECONDS), "proxy negotiation did not start")
            messenger.call("cancel", mapOf("id" to "cancel-proxy"))
            awaitUntil("proxy worker cancellation") { transport.activeRequestCount == 0 && workers.all { !it.isAlive } }
            proxy.await(allowFailure = true)
            expectEqual(listOf("dispatched"), messenger.eventMethods(), "proxy cancellation events")
            expectEqual(0, tracker.directConnections, "proxy cancellation direct fallback")
        }
    }

    private fun cancelDuringTls() {
        val clientHello = CountDownLatch(1)
        val server = RawServer { socket, _ ->
            val record = readExactly(socket.inputStream, 6)
            expectEqual(0x16, record[0].toInt(), "TLS handshake record")
            expectEqual(0x01, record[5].toInt(), "TLS ClientHello")
            clientHello.countDown()
            while (socket.inputStream.read() >= 0) {
            }
        }
        server.use {
            val messenger = DeviceMessenger()
            val transport = newTransport(
                messenger,
                { LoopbackSocket(server.port).also(::track) },
                clientTrust("opencode.p12"),
            )
            messenger.call("start", startArgs("cancel-tls"))
            expect(clientHello.await(5, TimeUnit.SECONDS), "client did not enter the TLS handshake")
            messenger.call("cancel", mapOf("id" to "cancel-tls"))
            awaitUntil("TLS worker cancellation") { transport.activeRequestCount == 0 && workers.all { !it.isAlive } }
            expectEqual(listOf("dispatched"), messenger.eventMethods(), "TLS cancellation events")
        }
    }

    private fun cancelDuringRequestWrite() {
        val requestBody = CountDownLatch(1)
        val requestWrite = CountDownLatch(1)
        val server = TlsServer("opencode.p12") { socket, _ ->
            readUntil(socket.inputStream, "\r\n\r\n")
            expectEqual(1, socket.inputStream.read(), "request body first byte")
            requestBody.countDown()
            while (socket.inputStream.read() >= 0) {
            }
        }
        server.use {
            val messenger = DeviceMessenger()
            var writeBlocked = false
            lateinit var raw: LoopbackSocket
            raw = LoopbackSocket(server.port) {
                if (!writeBlocked && requestBody.count == 0L) {
                    writeBlocked = true
                    requestWrite.countDown()
                    raw.awaitClosed()
                }
            }.also(::track)
            val transport = newTransport(messenger, { raw }, clientTrust("opencode.p12"))
            messenger.call("start", startArgs("cancel-write", body = ByteArray(16 * 1024 * 1024) { 1 }))
            expect(requestBody.await(5, TimeUnit.SECONDS), "server did not receive request body bytes")
            expect(requestWrite.await(5, TimeUnit.SECONDS), "client did not enter a later request write")
            messenger.call("cancel", mapOf("id" to "cancel-write"))
            awaitUntil("request-write cancellation") { transport.activeRequestCount == 0 && workers.all { !it.isAlive } }
            expectEqual(listOf("dispatched"), messenger.eventMethods(), "request-write cancellation events")
        }
    }

    private fun cancelBeforeResponseHeaders() {
        val requestRead = CountDownLatch(1)
        val server = TlsServer("opencode.p12") { socket, _ ->
            readHttpRequest(socket.inputStream)
            requestRead.countDown()
            Thread.sleep(10_000)
        }
        server.use {
            val messenger = DeviceMessenger()
            val transport = newTransport(messenger, { LoopbackSocket(server.port).also(::track) }, clientTrust("opencode.p12"))
            messenger.call("start", startArgs("cancel-response-head"))
            expect(requestRead.await(5, TimeUnit.SECONDS), "request was not read")
            messenger.call("cancel", mapOf("id" to "cancel-response-head"))
            awaitUntil("response-head cancellation") { transport.activeRequestCount == 0 && workers.all { !it.isAlive } }
            expectEqual(listOf("dispatched"), messenger.eventMethods(), "response-head cancellation events")
        }
    }

    private fun cancelAfterResponseHeaders() {
        val server = TlsServer("opencode.p12") { socket, _ ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw("HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\n")
            Thread.sleep(10_000)
        }
        server.use {
            val call = newCall()
            call.onHeaders = { call.cancel() }
            executeOpenCodeRequest(request(), call, { LoopbackSocket(server.port).also(::track) }, clientTrust("opencode.p12"))
            expect(call.cancelled, "headers did not trigger cancellation")
            expectEqual(1, call.headers.size, "headers count")
            expect(call.bodyBytes().isEmpty(), "body after cancellation")
            expectEqual(0, call.terminalEvents, "terminal events after cancellation")
        }
    }

    private fun cancelDuringBodyAck() {
        val payload = ByteArray(20_000) { 7 }
        val server = TlsServer("opencode.p12") { socket, _ ->
            readHttpRequest(socket.inputStream)
            socket.writeRaw("HTTP/1.1 200 OK\r\nContent-Length: ${payload.size}\r\n\r\n")
            socket.writeRaw(payload)
        }
        server.use {
            val messenger = DeviceMessenger()
            val transport = newTransport(messenger, { LoopbackSocket(server.port).also(::track) }, clientTrust("opencode.p12"))
            messenger.call("start", startArgs("cancel-ack"))
            awaitUntil("unacknowledged body") { messenger.events.count { it.method == "body" } == 1 }
            Thread.sleep(50)
            expectEqual(1, messenger.events.count { it.method == "body" }, "unacknowledged body demand")
            messenger.call("cancel", mapOf("id" to "cancel-ack"))
            awaitUntil("ack-wait cancellation") { transport.activeRequestCount == 0 && workers.all { !it.isAlive } }
            expectEqual(listOf("dispatched", "headers", "body"), messenger.eventMethods(), "ack cancellation events")
            messenger.call("ack", mapOf("id" to "cancel-ack", "sequence" to 0L))
            expectEqual(0, transport.activeRequestCount, "stale acknowledgement revived request")
        }
    }

    private fun channelToEnd(messenger: DeviceMessenger, id: String, body: ByteArray): String {
        val reply = messenger.call("start", startArgs(id, body = body))
        expectEqual(null, reply.error, "channel start $id")
        val acknowledged = HashSet<Long>()
        while (messenger.events.none { it.method in setOf("end", "error") && it.id == id }) {
            for (event in messenger.events.filter { it.method == "body" && it.id == id }) {
                val sequence = (event.args["sequence"] as Number).toLong()
                if (acknowledged.add(sequence)) {
                    expectEqual(null, messenger.call("ack", mapOf("id" to id, "sequence" to sequence)).error, "body ack")
                }
            }
            awaitUntil("stream body or terminal event") {
                messenger.events.any { it.method in setOf("end", "error") && it.id == id } ||
                    messenger.events.count { it.method == "body" && it.id == id } > acknowledged.size
            }
        }
        expect(messenger.events.none { it.method == "error" && it.id == id }, "stream error for $id")
        expectEqual(1, messenger.events.count { it.method == "end" && it.id == id }, "end count for $id")
        val out = ByteArrayOutputStream()
        messenger.events.filter { it.method == "body" && it.id == id }
            .sortedBy { (it.args["sequence"] as Number).toLong() }
            .forEach { out.write(it.args["bytes"] as ByteArray) }
        return out.toString(Charsets.UTF_8.name())
    }

    private fun request(proxy: OpenCodeProxy? = null, body: ByteArray = "{}".toByteArray(), timeoutMs: Int = 5000) =
        OpenCodeRequest(
            "device-${requestIds.incrementAndGet()}",
            URI(CHAT_URL),
            "POST",
            linkedMapOf("Authorization" to "Bearer device-test", "Content-Type" to "application/json"),
            body,
            proxy,
            timeoutMs,
        )

    private fun startArgs(id: String, proxy: OpenCodeProxy? = null, body: ByteArray = "{}".toByteArray()) = linkedMapOf(
        "id" to id,
        "url" to CHAT_URL,
        "method" to "POST",
        "headers" to linkedMapOf("Authorization" to "Bearer device-test", "Content-Type" to "application/json"),
        "body" to body,
        "proxy" to proxy?.let {
            mapOf("type" to it.type, "host" to it.host, "port" to it.port, "username" to it.username, "password" to it.password)
        },
        "timeoutMs" to 5000,
    )

    private fun newTransport(messenger: DeviceMessenger, socketFactory: () -> Socket, tlsFactory: SSLSocketFactory) =
        OpenCodeTransport(messenger, socketFactory, tlsFactory, { runnable ->
            Thread(runnable, "opencode-device-io").also { workers += it }.start()
        }).also(transports::add)

    private fun newCall() = DeviceCall().also(calls::add)

    private fun track(socket: Socket): Socket = socket.also(sockets::add)

    private fun clientTrust(vararg resources: String): SSLSocketFactory {
        val trustStore = KeyStore.getInstance(KeyStore.getDefaultType()).apply { load(null) }
        resources.forEachIndexed { index, resource ->
            val keyStore = loadPkcs12(resource)
            trustStore.setCertificateEntry("device-trust-$index", keyStore.getCertificate(keyStore.aliases().nextElement()))
        }
        val managers = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm()).apply { init(trustStore) }
        return SSLContext.getInstance("TLS").apply { init(null, managers.trustManagers, null) }.socketFactory
    }

    private fun serverContext(resource: String): SSLContext {
        val keys = loadPkcs12(resource)
        val managers = KeyManagerFactory.getInstance(KeyManagerFactory.getDefaultAlgorithm()).apply {
            init(keys, "changeit".toCharArray())
        }
        return SSLContext.getInstance("TLS").apply { init(managers.keyManagers, null, null) }
    }

    private fun loadPkcs12(resource: String): KeyStore = context.assets.open(resource).use { input ->
        KeyStore.getInstance("PKCS12").apply { load(input, "changeit".toCharArray()) }
    }

    private fun originServer(requests: MutableList<Triple<String, Map<String, String>, ByteArray>>) =
        TlsServer("opencode.p12") { socket, _ ->
            requests += readHttpRequest(socket.inputStream)
            socket.writeRaw("HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok")
        }

    private fun serveHttpConnect(socket: Socket, originPort: Int, records: MutableList<Pair<String, Map<String, String>>>) {
        val head = readUntil(socket.inputStream, "\r\n\r\n").toString(Charsets.ISO_8859_1)
        records += parseRequestHead(head)
        socket.writeRaw("HTTP/1.1 200 Connection Established\r\n\r\n")
        relay(socket, Socket("127.0.0.1", originPort))
    }

    private fun serveSocks(
        socket: Socket,
        originPort: Int,
        expectedUsername: String?,
        expectedPassword: String?,
        records: MutableList<SocksRecord>,
        rejectAuth: Boolean = false,
    ) {
        val input = socket.inputStream
        val output = socket.outputStream
        val greeting = readExactly(input, 2)
        expectEqual(5, greeting[0].toInt() and 0xff, "SOCKS greeting version")
        val methods = readExactly(input, greeting[1].toInt() and 0xff).map { it.toInt() and 0xff }
        val authenticated = expectedUsername != null
        val method = if (authenticated) 2 else 0
        expect(method in methods, "required SOCKS method was not offered")
        output.write(byteArrayOf(5, method.toByte()))
        output.flush()
        var username: ByteArray? = null
        var password: ByteArray? = null
        if (authenticated) {
            val authHead = readExactly(input, 2)
            expectEqual(1, authHead[0].toInt() and 0xff, "SOCKS auth version")
            username = readExactly(input, authHead[1].toInt() and 0xff)
            password = readExactly(input, readExactly(input, 1)[0].toInt() and 0xff)
            val accepted = !rejectAuth &&
                username.contentEquals(expectedUsername.orEmpty().toByteArray(Charsets.UTF_8)) &&
                password.contentEquals(expectedPassword.orEmpty().toByteArray(Charsets.UTF_8))
            output.write(byteArrayOf(1, (if (accepted) 0 else 1).toByte()))
            output.flush()
            if (!accepted) {
                records += SocksRecord(methods, username, password, null, null)
                return
            }
        }
        val connect = readExactly(input, 4)
        expectEqual(5, connect[0].toInt() and 0xff, "SOCKS connect version")
        expectEqual(1, connect[1].toInt() and 0xff, "SOCKS connect command")
        expectEqual(3, connect[3].toInt() and 0xff, "SOCKS domain address")
        val host = readExactly(input, readExactly(input, 1)[0].toInt() and 0xff).toString(Charsets.US_ASCII)
        val portBytes = readExactly(input, 2)
        val port = ((portBytes[0].toInt() and 0xff) shl 8) or (portBytes[1].toInt() and 0xff)
        records += SocksRecord(methods, username, password, host, port)
        val origin = Socket("127.0.0.1", originPort)
        output.write(byteArrayOf(5, 0, 0, 1, 127, 0, 0, 1, 0, 0))
        output.flush()
        relay(socket, origin)
    }

    private fun relay(client: Socket, origin: Socket) {
        val upstream = Thread({
            try {
                client.inputStream.copyTo(origin.outputStream)
                origin.outputStream.flush()
            } catch (_: Throwable) {
            } finally {
                runCatching { origin.shutdownOutput() }
            }
        }, "device-proxy-relay").apply { isDaemon = true; start() }
        try {
            origin.inputStream.copyTo(client.outputStream)
            client.outputStream.flush()
        } catch (_: Throwable) {
        } finally {
            runCatching { client.close() }
            runCatching { origin.close() }
            upstream.join(2000)
            expect(!upstream.isAlive, "proxy relay worker was retained")
        }
    }

    private fun assertDrained() {
        awaitUntil("request/worker drainage") {
            transports.all { it.activeRequestCount == 0 } && workers.all { !it.isAlive }
        }
        expect(calls.all { it.activeSockets.isEmpty() }, "call retained socket ownership")
        expect(sockets.all { it.isClosed }, "client socket remained open")
        expect(transports.all { it.activeRequestCount == 0 }, "transport retained a request")
        expect(workers.none { it.isAlive }, "I/O worker remained alive")
    }

    private abstract class ControlledServer : Closeable {
        abstract val port: Int
        abstract fun await(allowFailure: Boolean = false)
    }

    private inner class TlsServer(
        certificate: String,
        connections: Int = 1,
        private val handler: (SSLSocket, Int) -> Unit,
    ) : ControlledServer() {
        private val listener = serverContext(certificate).serverSocketFactory.createServerSocket(
            0,
            4,
            InetAddress.getByName("127.0.0.1"),
            ) as SSLServerSocket
        private val executor = Executors.newSingleThreadExecutor()
        private var failure: Throwable? = null
        val handshakes = CopyOnWriteArrayList<HandshakeRecord>()
        override val port: Int get() = listener.localPort
        private val future = executor.submit {
            try {
                repeat(connections) { index ->
                    listener.accept().use { accepted ->
                        val socket = accepted as SSLSocket
                        socket.soTimeout = 5000
                        socket.addHandshakeCompletedListener {
                            handshakes += HandshakeRecord(it.session.protocol, it.session.cipherSuite, it.session.peerHost)
                        }
                        socket.startHandshake()
                        handler(socket, index)
                    }
                }
            } catch (error: Throwable) {
                failure = error
            }
        }

        override fun await(allowFailure: Boolean) {
            future.get(12, TimeUnit.SECONDS)
            if (!allowFailure) failure?.let { throw AssertionError("controlled TLS server failed", it) }
        }

        override fun close() {
            listener.close()
            executor.shutdownNow()
            runCatching { future.get(200, TimeUnit.MILLISECONDS) }
        }
    }

    private inner class RawServer(
        connections: Int = 1,
        private val handler: (Socket, Int) -> Unit,
    ) : ControlledServer() {
        private val listener = ServerSocket(0, 4, InetAddress.getByName("127.0.0.1"))
        private val executor = Executors.newSingleThreadExecutor()
        private var failure: Throwable? = null
        override val port: Int get() = listener.localPort
        private val future = executor.submit {
            try {
                repeat(connections) { index ->
                    listener.accept().use { socket ->
                        socket.soTimeout = 5000
                        handler(socket, index)
                    }
                }
            } catch (error: Throwable) {
                failure = error
            }
        }

        override fun await(allowFailure: Boolean) {
            future.get(12, TimeUnit.SECONDS)
            if (!allowFailure) failure?.let { throw AssertionError("controlled raw server failed", it) }
        }

        override fun close() {
            listener.close()
            executor.shutdownNow()
            runCatching { future.get(200, TimeUnit.MILLISECONDS) }
        }
    }

    private inner class LoopbackSocket(
        private val localPort: Int,
        private val onWrite: (() -> Unit)? = null,
    ) : Socket() {
        private val delegate = Socket()
        private val closed = CountDownLatch(1)
        val requestedEndpoints = CopyOnWriteArrayList<String>()
        override fun connect(endpoint: SocketAddress?) = connect(endpoint, 0)
        override fun connect(endpoint: SocketAddress?, timeout: Int) {
            val requested = endpoint as InetSocketAddress
            requestedEndpoints += "${requested.hostString}:${requested.port}"
            val local = InetSocketAddress(InetAddress.getByName("127.0.0.1"), localPort)
            if (timeout > 0) delegate.connect(local, timeout) else delegate.connect(local)
        }
        override fun getInputStream() = delegate.getInputStream()
        override fun getOutputStream(): java.io.OutputStream {
            val output = delegate.outputStream
            val observer = onWrite ?: return output
            return object : java.io.FilterOutputStream(output) {
                override fun write(bytes: ByteArray, offset: Int, length: Int) {
                    observer()
                    out.write(bytes, offset, length)
                }
                override fun write(value: Int) {
                    observer()
                    out.write(value)
                }
            }
        }
        override fun close() {
            try {
                delegate.close()
            } finally {
                closed.countDown()
            }
        }
        fun awaitClosed() = closed.await(10, TimeUnit.SECONDS)
        override fun isClosed() = delegate.isClosed
        override fun isConnected() = delegate.isConnected
        override fun isBound() = delegate.isBound
        override fun getLocalPort() = delegate.localPort
        override fun getPort() = delegate.port
        override fun getInetAddress(): InetAddress? = delegate.inetAddress
        override fun getRemoteSocketAddress(): SocketAddress? = delegate.remoteSocketAddress
        override fun getLocalSocketAddress(): SocketAddress? = delegate.localSocketAddress
        override fun getSoTimeout() = delegate.soTimeout
        override fun setSoTimeout(timeout: Int) { delegate.soTimeout = timeout }
        override fun setTcpNoDelay(on: Boolean) { delegate.tcpNoDelay = on }
        override fun setKeepAlive(on: Boolean) { delegate.keepAlive = on }
        override fun setReuseAddress(on: Boolean) { delegate.reuseAddress = on }
        override fun shutdownInput() = delegate.shutdownInput()
        override fun shutdownOutput() = delegate.shutdownOutput()
    }

    private class BlockingConnectSocket : Socket() {
        val started = CountDownLatch(1)
        private val closed = CountDownLatch(1)
        override fun connect(endpoint: SocketAddress?) = connect(endpoint, 0)
        override fun connect(endpoint: SocketAddress?, timeout: Int) {
            started.countDown()
            if (!closed.await(10, TimeUnit.SECONDS)) throw java.net.SocketTimeoutException("not cancelled")
            throw java.net.SocketException("Socket closed")
        }
        override fun close() = closed.countDown()
        override fun isClosed() = closed.count == 0L
    }

    private inner class ProxySockets {
        val endpoints = CopyOnWriteArrayList<String>()
        val directConnections: Int get() = endpoints.count { it.startsWith("opencode.ai:") }
        fun create(): Socket = object : Socket() {
            override fun connect(endpoint: SocketAddress?) = connect(endpoint, 0)
            override fun connect(endpoint: SocketAddress?, timeout: Int) {
                val address = endpoint as InetSocketAddress
                endpoints += "${address.hostString}:${address.port}"
                if (timeout > 0) super.connect(endpoint, timeout) else super.connect(endpoint)
            }
        }
    }

    private class RecordingTlsFactory(private val delegate: SSLSocketFactory) : SSLSocketFactory() {
        @Volatile var last: SSLSocket? = null
        @Volatile var lastHost: String? = null
        override fun getDefaultCipherSuites(): Array<String> = delegate.defaultCipherSuites
        override fun getSupportedCipherSuites(): Array<String> = delegate.supportedCipherSuites
        override fun createSocket(s: Socket?, host: String?, port: Int, autoClose: Boolean): Socket =
            delegate.createSocket(s, host, port, autoClose).also {
                lastHost = host
                last = it as SSLSocket
            }
        override fun createSocket(host: String?, port: Int): Socket = delegate.createSocket(host, port)
        override fun createSocket(host: String?, port: Int, localHost: InetAddress?, localPort: Int): Socket =
            delegate.createSocket(host, port, localHost, localPort)
        override fun createSocket(address: InetAddress?, port: Int): Socket = delegate.createSocket(address, port)
        override fun createSocket(address: InetAddress?, port: Int, localAddress: InetAddress?, localPort: Int): Socket =
            delegate.createSocket(address, port, localAddress, localPort)
    }

    private class DeviceCall : OpenCodeCall {
        data class Headers(val statusCode: Int)
        val headers = CopyOnWriteArrayList<Headers>()
        val errors = CopyOnWriteArrayList<Pair<String, String>>()
        val completes = AtomicInteger()
        val activeSockets = CopyOnWriteArrayList<Socket>()
        private val body = ByteArrayOutputStream()
        private val lock = Object()
        @Volatile var cancelled = false
        var onHeaders: () -> Unit = {}
        val terminalEvents: Int get() = completes.get() + errors.size
        override val isCancelled: Boolean get() = cancelled

        override fun own(socket: Socket) {
            val close = synchronized(lock) {
                if (cancelled || terminalEvents > 0) true else {
                    activeSockets += socket
                    false
                }
            }
            if (close) runCatching { socket.close() }
        }

        override fun emitHeaders(statusCode: Int, reasonPhrase: String?, headers: Map<String, String>, contentLength: Long?) {
            if (!cancelled) this.headers += Headers(statusCode)
            onHeaders()
        }

        override fun emitBody(bytes: ByteArray) {
            if (!cancelled) synchronized(body) { body.write(bytes) }
        }

        override fun cancel() {
            if (cancelled) return
            cancelled = true
            closeOwned()
        }

        override fun complete() {
            if (cancelled) return
            completes.incrementAndGet()
            closeOwned()
        }

        override fun fail(code: String, message: String) {
            if (cancelled) return
            errors += code to message
            closeOwned()
        }

        override fun acknowledge(sequence: Long) = Unit

        fun bodyBytes(): ByteArray = synchronized(body) { body.toByteArray() }

        private fun closeOwned() {
            val owned = synchronized(lock) {
                val copy = activeSockets.toList()
                activeSockets.clear()
                copy
            }
            owned.forEach { runCatching { it.close() } }
        }
    }

    private class DeviceMessenger : BinaryMessenger {
        data class Reply(val value: Any? = null, val error: FlutterException? = null)
        val codec = StandardMethodCodec.INSTANCE
        val events = CopyOnWriteArrayList<DeviceEvent>()
        val offMainSends = AtomicInteger()
        private var handler: BinaryMessenger.BinaryMessageHandler? = null

        override fun setMessageHandler(channel: String, handler: BinaryMessenger.BinaryMessageHandler?) {
            this.handler = handler
        }

        override fun send(channel: String, message: ByteBuffer?) {
            send(channel, message, null)
        }

        override fun send(channel: String, message: ByteBuffer?, callback: BinaryMessenger.BinaryReply?) {
            if (Looper.myLooper() != Looper.getMainLooper()) offMainSends.incrementAndGet()
            val call = codec.decodeMethodCall(requireNotNull(message).apply { flip() })
            @Suppress("UNCHECKED_CAST")
            events += DeviceEvent(call.method, call.arguments as Map<String, Any?>)
            callback?.reply(null)
        }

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
    }

    private data class DeviceEvent(val method: String, val args: Map<String, Any?>) {
        val id: String? get() = args["id"] as? String
    }

    private data class HandshakeRecord(val protocol: String, val cipherSuite: String, val peerHost: String)
    private data class SocksRecord(
        val methods: List<Int>,
        val username: ByteArray?,
        val password: ByteArray?,
        val host: String?,
        val port: Int?,
    )

    companion object {
        private const val TAG = "OpenCodeDeviceChecks"
        private const val CHAT_URL = "https://opencode.ai/inference/v1/chat/completions"
    }
}

private fun readHttpRequest(input: InputStream): Triple<String, Map<String, String>, ByteArray> {
    val head = readUntil(input, "\r\n\r\n").toString(Charsets.ISO_8859_1)
    val (line, headers) = parseRequestHead(head)
    val length = headers.entries.firstOrNull { it.key.equals("Content-Length", true) }?.value?.toInt() ?: 0
    return Triple(line, headers, readExactly(input, length))
}

private fun parseRequestHead(head: String): Pair<String, Map<String, String>> {
    val lines = head.split("\r\n")
    val headers = LinkedHashMap<String, String>()
    for (line in lines.drop(1)) {
        if (line.isEmpty()) continue
        val colon = line.indexOf(':')
        if (colon <= 0) throw AssertionError("Malformed request header")
        val name = line.substring(0, colon)
        headers[headers.keys.firstOrNull { it.equals(name, true) } ?: name] = line.substring(colon + 1).trim()
    }
    return lines.first() to headers
}

private fun readUntil(input: InputStream, delimiter: String): ByteArray {
    val marker = delimiter.toByteArray(Charsets.ISO_8859_1)
    val out = ByteArrayOutputStream()
    while (true) {
        val value = input.read()
        if (value < 0) throw EOFException("EOF before delimiter")
        out.write(value)
        val bytes = out.toByteArray()
        if (bytes.size >= marker.size && bytes.copyOfRange(bytes.size - marker.size, bytes.size).contentEquals(marker)) {
            return bytes.copyOfRange(0, bytes.size - marker.size)
        }
    }
}

private fun readExactly(input: InputStream, length: Int): ByteArray {
    val out = ByteArray(length)
    var offset = 0
    while (offset < length) {
        val count = input.read(out, offset, length - offset)
        if (count < 0) throw EOFException("Truncated input")
        offset += count
    }
    return out
}

private fun Socket.writeRaw(text: String) = writeRaw(text.toByteArray(Charsets.ISO_8859_1))

private fun Socket.writeRaw(bytes: ByteArray) {
    outputStream.write(bytes)
    outputStream.flush()
}

private fun expect(value: Boolean, message: String) {
    if (!value) throw AssertionError(message)
}

private fun expectEqual(expected: Any?, actual: Any?, label: String) {
    if (expected != actual) throw AssertionError("$label: expected <$expected>, actual <$actual>")
}

private fun expectBytes(expected: ByteArray?, actual: ByteArray?, label: String) {
    if (expected == null || actual == null) {
        if (expected !== actual) throw AssertionError("$label: expected ${expected?.size}, actual ${actual?.size}")
    } else if (!expected.contentEquals(actual)) {
        throw AssertionError("$label: expected ${expected.size} bytes, actual ${actual.size} bytes")
    }
}

private fun awaitUntil(description: String, timeoutMs: Long = 7000, condition: () -> Boolean) {
    val deadline = System.nanoTime() + TimeUnit.MILLISECONDS.toNanos(timeoutMs)
    while (!condition()) {
        if (System.nanoTime() >= deadline) throw AssertionError("Timed out waiting for $description")
        Thread.sleep(10)
    }
}
