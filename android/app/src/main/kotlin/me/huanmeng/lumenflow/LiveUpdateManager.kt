package me.huanmeng.lumenflow

import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import androidx.annotation.RequiresApi
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class LiveUpdateManager : MethodCallHandler {
    private var context: Context? = null
    private var channel: MethodChannel? = null

    companion object {
        const val CHANNEL = "me.huanmeng.lumenflow/live_update"
    }

    fun initialize(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        val appContext = flutterPluginBinding.applicationContext
        context = appContext
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager =
                appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            SnackbarNotificationManager.initialize(appContext, notificationManager)
        }
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler(this)
        }
    }

    fun dispose() {
        channel?.setMethodCallHandler(null)
        channel = null
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "startLiveUpdate" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
                    val started = startLiveUpdate(
                        title = call.argument<String>("title") ?: "LumenFlow",
                        statusText = call.argument<String>("statusText"),
                        shortCriticalText = call.argument<String>("shortCriticalText"),
                    )
                    result.success(started)
                } else {
                    result.error("UNSUPPORTED_SDK", "Live Update requires Android 16 (BAKLAVA)", null)
                }
            }
            "isLiveUpdateAvailable" -> {
                result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA)
            }
            "canPostPromotedNotifications" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
                    result.success(SnackbarNotificationManager.canPostPromotedNotifications(context))
                } else {
                    result.success(false)
                }
            }
            "openPromotionSettings" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
                    result.success(openPromotionSettings())
                } else {
                    result.success(false)
                }
            }
            "stopLiveUpdate" -> {
                SnackbarNotificationManager.cancel(context)
                result.success(true)
            }
            "updateContent" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
                    SnackbarNotificationManager.updateContent(
                        context = context,
                        content = call.argument<String>("content") ?: "",
                        isThinking = call.argument<Boolean>("isThinking") ?: false,
                        shortCriticalText = call.argument<String>("shortCriticalText"),
                        fallbackText = call.argument<String>("fallbackText"),
                    )
                }
                result.success(true)
            }
            "completeLiveUpdate" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
                    SnackbarNotificationManager.complete(
                        context = context,
                        title = call.argument<String>("title"),
                        content = call.argument<String>("content"),
                        shortCriticalText = call.argument<String>("shortCriticalText"),
                    )
                    result.success(true)
                } else {
                    result.success(false)
                }
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    @RequiresApi(Build.VERSION_CODES.BAKLAVA)
    private fun startLiveUpdate(
        title: String,
        statusText: String?,
        shortCriticalText: String?,
    ): Boolean {
        val ctx = context ?: return false
        return SnackbarNotificationManager.start(
            context = ctx,
            title = title,
            statusText = statusText,
            shortCriticalText = shortCriticalText,
        )
    }

    @RequiresApi(Build.VERSION_CODES.BAKLAVA)
    private fun openPromotionSettings(): Boolean {
        val ctx = context ?: return false
        val promotionIntent = Intent(Settings.ACTION_APP_NOTIFICATION_PROMOTION_SETTINGS).apply {
            putExtra(Settings.EXTRA_APP_PACKAGE, ctx.packageName)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        return try {
            ctx.startActivity(promotionIntent)
            true
        } catch (_: ActivityNotFoundException) {
            val fallbackIntent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, ctx.packageName)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            try {
                ctx.startActivity(fallbackIntent)
                true
            } catch (_: Exception) {
                false
            }
        } catch (_: Exception) {
            false
        }
    }
}
