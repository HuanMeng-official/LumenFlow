package me.huanmeng.lumenflow

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.concurrent.atomic.AtomicInteger

class BackgroundExecutionManager : MethodCallHandler {
    private var context: Context? = null
    private var channel: MethodChannel? = null
    private val activeTasks = AtomicInteger(0)

    companion object {
        const val CHANNEL = "me.huanmeng.lumenflow/background_execution"
    }

    fun initialize(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler(this)
        }
    }

    fun dispose() {
        val ctx = context
        if (ctx != null && activeTasks.getAndSet(0) > 0) {
            AiGenerationForegroundService.stop(ctx, keepNotification = false)
        }
        channel?.setMethodCallHandler(null)
        channel = null
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        val ctx = context
        if (ctx == null) {
            result.success(false)
            return
        }

        when (call.method) {
            "beginTask" -> {
                val title = call.argument<String>("title")
                val statusText = call.argument<String>("statusText")
                val shortCriticalText = call.argument<String>("shortCriticalText")
                val useLiveUpdate = call.argument<Boolean>("useLiveUpdate") ?: false

                val count = activeTasks.incrementAndGet()
                val started = if (count == 1 || !AiGenerationForegroundService.isActive()) {
                    AiGenerationForegroundService.start(
                        context = ctx,
                        title = title,
                        statusText = statusText,
                        shortCriticalText = shortCriticalText,
                        useLiveUpdate = useLiveUpdate,
                    )
                } else {
                    true
                }
                if (!started) {
                    activeTasks.updateAndGet { current -> if (current > 0) current - 1 else 0 }
                }
                result.success(started)
            }
            "endTask" -> {
                val keepNotification = call.argument<Boolean>("keepNotification") ?: false
                val remaining = activeTasks.updateAndGet { current ->
                    if (current > 0) current - 1 else 0
                }
                if (remaining == 0) {
                    AiGenerationForegroundService.stop(ctx, keepNotification = keepNotification)
                }
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }
}
