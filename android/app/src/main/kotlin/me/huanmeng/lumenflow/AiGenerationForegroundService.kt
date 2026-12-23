package me.huanmeng.lumenflow

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.util.Log
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

/**
 * Lightweight foreground service (dataSync) that keeps the app process out of
 * Android's background network/CPU freeze while an AI response is streaming.
 *
 * Shares [SnackbarNotificationManager.NOTIFICATION_ID] with Android 16+ Live
 * Updates so users never see duplicate notifications.
 */
class AiGenerationForegroundService : Service() {
    companion object {
        private const val TAG = "AiGenFgs"
        private const val ACTION_START = "me.huanmeng.lumenflow.action.START_AI_FGS"
        private const val ACTION_STOP = "me.huanmeng.lumenflow.action.STOP_AI_FGS"
        private const val EXTRA_TITLE = "extra_title"
        private const val EXTRA_STATUS_TEXT = "extra_status_text"
        private const val EXTRA_SHORT_CRITICAL_TEXT = "extra_short_critical_text"
        private const val EXTRA_USE_LIVE_UPDATE = "extra_use_live_update"
        private const val EXTRA_KEEP_NOTIFICATION = "extra_keep_notification"

        private const val WAKE_LOCK_TAG = "LumenFlow:AiGenerationWakeLock"
        private const val MAX_WAKE_LOCK_MS = 10 * 60 * 1000L // 10 minutes safety cap

        @Volatile
        private var serviceActive = false

        @Volatile
        private var serviceRequested = false

        @Volatile
        private var pendingKeepNotification = false

        fun isActive(): Boolean = serviceActive

        fun start(
            context: Context,
            title: String?,
            statusText: String?,
            shortCriticalText: String?,
            useLiveUpdate: Boolean,
        ): Boolean {
            val appCtx = context.applicationContext ?: context
            if (useLiveUpdate && Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
                SnackbarNotificationManager.prepareSession(
                    context = appCtx,
                    title = title,
                    statusText = statusText,
                    shortCriticalText = shortCriticalText,
                )
            }
            serviceRequested = true
            pendingKeepNotification = false
            val intent = Intent(appCtx, AiGenerationForegroundService::class.java).apply {
                action = ACTION_START
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_STATUS_TEXT, statusText)
                putExtra(EXTRA_SHORT_CRITICAL_TEXT, shortCriticalText)
                putExtra(EXTRA_USE_LIVE_UPDATE, useLiveUpdate)
            }
            return try {
                ContextCompat.startForegroundService(appCtx, intent)
                true
            } catch (e: Exception) {
                serviceRequested = false
                Log.w(TAG, "Unable to start foreground service; falling back to normal execution", e)
                false
            }
        }

        fun stop(context: Context, keepNotification: Boolean) {
            val appCtx = context.applicationContext ?: context
            serviceRequested = false
            pendingKeepNotification = keepNotification
            if (!serviceActive) {
                if (!keepNotification) {
                    SnackbarNotificationManager.cancel(appCtx)
                }
                return
            }
            val intent = Intent(appCtx, AiGenerationForegroundService::class.java).apply {
                action = ACTION_STOP
                putExtra(EXTRA_KEEP_NOTIFICATION, keepNotification)
            }
            try {
                appCtx.startService(intent)
            } catch (e: Exception) {
                Log.w(TAG, "Unable to deliver stop intent; calling stopService directly", e)
                try {
                    appCtx.stopService(Intent(appCtx, AiGenerationForegroundService::class.java))
                } catch (_: Exception) {
                }
            }
        }
    }

    private var wakeLock: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                if (serviceRequested) {
                    // 新的前台任务已请求启动，忽略过期的停止指令以免释放新任务的 WakeLock。
                    return START_NOT_STICKY
                }
                val keepNotification = intent.getBooleanExtra(EXTRA_KEEP_NOTIFICATION, false)
                stopGracefully(keepNotification, startId = startId)
                return START_NOT_STICKY
            }
            else -> {
                val title = intent?.getStringExtra(EXTRA_TITLE)
                val statusText = intent?.getStringExtra(EXTRA_STATUS_TEXT)
                val shortCriticalText = intent?.getStringExtra(EXTRA_SHORT_CRITICAL_TEXT)
                val useLiveUpdate = intent?.getBooleanExtra(EXTRA_USE_LIVE_UPDATE, false) ?: false

                val notification = SnackbarNotificationManager.buildForegroundNotification(
                    context = applicationContext,
                    title = title,
                    statusText = statusText,
                    shortCriticalText = shortCriticalText,
                    useLiveUpdate = useLiveUpdate,
                )

                val fgsType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
                } else {
                    0
                }

                try {
                    ServiceCompat.startForeground(
                        this,
                        SnackbarNotificationManager.NOTIFICATION_ID,
                        notification,
                        fgsType,
                    )
                    serviceActive = true
                    if (!serviceRequested) {
                        /*
                         * Stop was requested before onStartCommand ran; stop now
                         * after satisfying Android's startForeground() contract.
                         */
                        stopGracefully(pendingKeepNotification)
                        return START_NOT_STICKY
                    }
                    acquireWakeLock()
                } catch (e: Exception) {
                    Log.w(TAG, "startForeground failed", e)
                    serviceActive = false
                    releaseWakeLock()
                    stopSelf()
                }
                return START_NOT_STICKY
            }
        }
    }

    override fun onTimeout(startId: Int, fgsType: Int) {
        Log.w(TAG, "Foreground service timeout reached (fgsType=$fgsType); stopping gracefully")
        stopGracefully(keepNotification = false)
    }

    override fun onDestroy() {
        serviceActive = false
        releaseWakeLock()
        super.onDestroy()
    }

    private fun stopGracefully(keepNotification: Boolean, startId: Int? = null) {
        serviceActive = false
        releaseWakeLock()
        try {
            val mode = if (keepNotification) {
                ServiceCompat.STOP_FOREGROUND_DETACH
            } else {
                ServiceCompat.STOP_FOREGROUND_REMOVE
            }
            ServiceCompat.stopForeground(this, mode)
        } catch (e: Exception) {
            Log.w(TAG, "stopForeground failed", e)
        }
        if (startId != null) {
            stopSelfResult(startId)
        } else {
            stopSelf()
        }
    }

    private fun acquireWakeLock() {
        try {
            if (wakeLock?.isHeld == true) return
            val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return
            wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, WAKE_LOCK_TAG).apply {
                setReferenceCounted(false)
                acquire(MAX_WAKE_LOCK_MS)
            }
        } catch (e: Exception) {
            Log.w(TAG, "Failed to acquire wake lock", e)
        }
    }

    private fun releaseWakeLock() {
        try {
            wakeLock?.let { lock ->
                if (lock.isHeld) {
                    lock.release()
                }
            }
        } catch (e: Exception) {
            Log.w(TAG, "Failed to release wake lock", e)
        } finally {
            wakeLock = null
        }
    }
}
