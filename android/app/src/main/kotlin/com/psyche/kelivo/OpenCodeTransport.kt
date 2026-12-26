package com.psyche.kelivo

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.net.Socket
import java.net.URI
import javax.net.ssl.SSLSocketFactory

internal data class OpenCodeProxy(
    val type: String,
    val host: String,
    val port: Int,
    val username: String? = null,
    val password: String? = null,
)

internal class OpenCodeRequest(
    val id: String,
    val uri: URI,
    val method: String,
    val headers: Map<String, String>,
    val body: ByteArray,
    val proxy: OpenCodeProxy?,
    val timeoutMs: Int,
)

internal interface OpenCodeCall {
    val isCancelled: Boolean
    fun own(socket: Socket)
    fun emitHeaders(
        statusCode: Int,
        reasonPhrase: String?,
        headers: Map<String, String>,
        contentLength: Long?,
    )
    fun emitBody(bytes: ByteArray)
    fun cancel()
    fun complete()
    fun fail(code: String, message: String)
    fun acknowledge(sequence: Long)
}

internal class OpenCodeTransport(
    messenger: BinaryMessenger,
    private val socketFactory: () -> Socket = { Socket() },
    private val tlsFactory: SSLSocketFactory = SSLSocketFactory.getDefault() as SSLSocketFactory,
    private val worker: (Runnable) -> Unit = { runnable ->
        Thread(runnable, "opencode-http").apply { isDaemon = true }.start()
    },
    private val mainHandler: Handler = Handler(Looper.getMainLooper()),
) {
    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private val active = HashMap<String, ChannelCall>()

    internal val activeRequestCount: Int
        get() = active.size

    init {
        channel.setMethodCallHandler { call, result -> handle(call, result) }
    }

    private fun handle(call: io.flutter.plugin.common.MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> handleStart(call.arguments, result)
            "cancel" -> handleCancel(call.arguments, result)
            "ack" -> handleAck(call.arguments, result)
            else -> result.notImplemented()
        }
    }

    private fun dispatchOnMain(action: () -> Unit) {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            action()
        } else {
            mainHandler.post(action)
        }
    }

    private fun handleStart(raw: Any?, result: MethodChannel.Result) {
        val request = try {
            parseStart(raw)
        } catch (error: OpenCodeValidationException) {
            result.error(error.code, error.message, null)
            return
        } catch (_: Exception) {
            result.error("invalid_request", "Invalid start arguments", null)
            return
        }
        if (active.containsKey(request.id)) {
            result.error("duplicate_request", "Request id is already active", null)
            return
        }
        val call = ChannelCall(request)
        active[request.id] = call
        result.success(mapOf("id" to request.id))
        worker(Runnable {
            if (!call.isActive) return@Runnable
            dispatchOnMain {
                if (call.isActive) {
                    channel.invokeMethod("dispatched", mapOf("id" to request.id))
                }
            }
            executeOpenCodeRequest(request, call, socketFactory, tlsFactory)
        })
    }

    private fun handleCancel(raw: Any?, result: MethodChannel.Result) {
        val id = (raw as? Map<*, *>)?.get("id") as? String
        if (id == null) {
            result.error("invalid_request", "cancel requires a request id", null)
            return
        }
        active.remove(id)?.cancel()
        result.success(null)
    }

    private fun handleAck(raw: Any?, result: MethodChannel.Result) {
        val map = raw as? Map<*, *>
        val id = map?.get("id") as? String
        val sequence = (map?.get("sequence") as? Number)?.toLong()
        if (id == null || sequence == null) {
            result.error("invalid_request", "ack requires id and sequence", null)
            return
        }
        if (sequence >= 0) active[id]?.acknowledge(sequence)
        result.success(null)
    }

    private fun parseStart(raw: Any?): OpenCodeRequest {
        val map = raw as? Map<*, *>
            ?: throw OpenCodeValidationException("invalid_request", "start requires an argument map")
        val id = map["id"] as? String
            ?: throw OpenCodeValidationException("invalid_request", "start requires a string id")
        if (id.isEmpty() || id.length > 128 || id.any { it.code < 0x21 || it.code > 0x7E }) {
            throw OpenCodeValidationException("invalid_request", "Request id is invalid")
        }
        val url = map["url"] as? String
            ?: throw OpenCodeValidationException("invalid_request", "start requires a string url")
        val uri = try {
            URI(url)
        } catch (_: Exception) {
            throw OpenCodeValidationException("invalid_url", "Invalid request URL")
        }
        val method = map["method"] as? String
            ?: throw OpenCodeValidationException("invalid_request", "start requires a string method")
        val headersRaw = map["headers"] as? Map<*, *>
            ?: throw OpenCodeValidationException("invalid_header", "start requires a string map of headers")
        val headers = LinkedHashMap<String, String>()
        for ((key, value) in headersRaw) {
            if (key !is String || value !is String) {
                throw OpenCodeValidationException("invalid_header", "Headers must map strings to strings")
            }
            headers[key] = value
        }
        val body = map["body"] as? ByteArray
            ?: throw OpenCodeValidationException("invalid_request", "start requires a byte body")
        val timeout = (map["timeoutMs"] as? Number)?.toLong()
            ?: throw OpenCodeValidationException("invalid_request", "start requires an integer timeoutMs")
        if (timeout < 0 || timeout > Int.MAX_VALUE) {
            throw OpenCodeValidationException("invalid_timeout", "timeoutMs must be non-negative")
        }
        val proxy = parseProxy(map["proxy"])
        validateOpenCodeRequest(uri, method, headers, body.size, proxy, timeout.toInt())
        return OpenCodeRequest(id, uri, method, headers, body, proxy, timeout.toInt())
    }

    private fun parseProxy(raw: Any?): OpenCodeProxy? {
        if (raw == null) return null
        val map = raw as? Map<*, *>
            ?: throw OpenCodeValidationException("invalid_proxy", "Proxy must be a map")
        val type = map["type"] as? String
            ?: throw OpenCodeValidationException("invalid_proxy", "Proxy requires a type")
        val host = map["host"] as? String
            ?: throw OpenCodeValidationException("invalid_proxy", "Proxy requires a host")
        val port = (map["port"] as? Number)?.toLong()
            ?: throw OpenCodeValidationException("invalid_proxy", "Proxy requires an integer port")
        if (port < 1 || port > 65535) {
            throw OpenCodeValidationException("invalid_proxy", "Proxy port is out of range")
        }
        val usernameRaw = map["username"]
        if (usernameRaw != null && usernameRaw !is String) {
            throw OpenCodeValidationException("invalid_proxy", "Proxy username must be a string")
        }
        val passwordRaw = map["password"]
        if (passwordRaw != null && passwordRaw !is String) {
            throw OpenCodeValidationException("invalid_proxy", "Proxy password must be a string")
        }
        val proxy = OpenCodeProxy(
            type = type,
            host = host,
            port = port.toInt(),
            username = usernameRaw as String?,
            password = passwordRaw as String?,
        )
        validateOpenCodeProxy(proxy)
        return proxy
    }

    private inner class ChannelCall(private val request: OpenCodeRequest) : OpenCodeCall {
        private val id = request.id
        private val lock = Object()
        @Volatile private var activeFlag = true
        @Volatile private var cancelledFlag = false
        private var terminalRequested = false
        private var headersEmitted = false
        private var nextSequence = 0L
        private var pendingAck = -1L
        private val ownedSockets = ArrayList<Socket>()

        val isActive: Boolean
            get() = activeFlag

        override val isCancelled: Boolean
            get() = cancelledFlag

        override fun own(socket: Socket) {
            val closeNow = synchronized(lock) {
                if (cancelledFlag || !activeFlag || terminalRequested) {
                    true
                } else {
                    ownedSockets += socket
                    false
                }
            }
            if (closeNow) runCatching { socket.close() }
        }

        override fun emitHeaders(
            statusCode: Int,
            reasonPhrase: String?,
            headers: Map<String, String>,
            contentLength: Long?,
        ) {
            val shouldEmit = synchronized(lock) {
                if (cancelledFlag || !activeFlag || headersEmitted || terminalRequested) {
                    false
                } else {
                    headersEmitted = true
                    true
                }
            }
            if (!shouldEmit) return
            postEvent(
                "headers",
                linkedMapOf(
                    "id" to id,
                    "statusCode" to statusCode,
                    "reasonPhrase" to reasonPhrase,
                    "headers" to headers,
                    "contentLength" to contentLength,
                ),
            )
        }

        override fun emitBody(bytes: ByteArray) {
            if (bytes.size > MAX_BODY_CHUNK) {
                throw HttpFailure("protocol_error", "Body chunk exceeds the transport limit")
            }
            val sequence: Long
            synchronized(lock) {
                if (cancelledFlag || !activeFlag || terminalRequested) throw CancelledException()
                sequence = nextSequence++
                pendingAck = sequence
            }
            postEvent(
                "body",
                mapOf("id" to id, "sequence" to sequence, "bytes" to bytes),
            )
            synchronized(lock) {
                while (!cancelledFlag && activeFlag && pendingAck == sequence) {
                    lock.wait()
                }
                if (cancelledFlag || !activeFlag) throw CancelledException()
            }
        }

        override fun acknowledge(sequence: Long) {
            synchronized(lock) {
                if (sequence < 0 || pendingAck != sequence) return
                pendingAck = -1L
                lock.notifyAll()
            }
        }

        override fun cancel() {
            val toClose: List<Socket>
            synchronized(lock) {
                if (cancelledFlag) return
                cancelledFlag = true
                activeFlag = false
                pendingAck = -1L
                toClose = ownedSockets.toList()
                ownedSockets.clear()
                lock.notifyAll()
            }
            toClose.forEach { runCatching { it.close() } }
        }

        override fun complete() {
            if (!claimTerminal()) return
            closeOwnedSockets()
            postTerminal("end", mapOf("id" to id))
        }

        override fun fail(code: String, message: String) {
            if (cancelledFlag) return
            if (!claimTerminal()) return
            closeOwnedSockets()
            postTerminal("error", mapOf("id" to id, "code" to code, "message" to message))
        }

        private fun claimTerminal(): Boolean = synchronized(lock) {
            if (cancelledFlag || !activeFlag || terminalRequested) {
                false
            } else {
                terminalRequested = true
                true
            }
        }

        private fun postEvent(method: String, args: Map<String, Any?>) {
            dispatchOnMain {
                if (active[id] === this) {
                    channel.invokeMethod(method, args)
                }
            }
        }

        private fun postTerminal(method: String, args: Map<String, Any?>) {
            dispatchOnMain {
                if (active[id] === this) {
                    active.remove(id)
                    activeFlag = false
                    channel.invokeMethod(method, args)
                }
            }
        }

        private fun closeOwnedSockets() {
            val toClose = synchronized(lock) {
                val copy = ownedSockets.toList()
                ownedSockets.clear()
                copy
            }
            toClose.forEach { runCatching { it.close() } }
        }
    }

    companion object {
        const val CHANNEL_NAME = "kelivo/opencode_free"

        fun register(messenger: BinaryMessenger): OpenCodeTransport =
            OpenCodeTransport(messenger)
    }
}
