package me.huanmeng.lumenflow

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import androidx.annotation.RequiresApi
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationCompat.ProgressStyle
import androidx.core.content.ContextCompat
import androidx.core.graphics.drawable.IconCompat
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicLong
import kotlin.math.exp

object SnackbarNotificationManager {
    private const val TAG = "LiveUpdate"
    const val CHANNEL_ID = "live_updates_channel_id"
    private const val CHANNEL_NAME = "LumenFlow Live Updates"
    const val BACKGROUND_CHANNEL_ID = "background_generation_channel_id"
    private const val BACKGROUND_CHANNEL_NAME = "LumenFlow Background Generation"
    const val NOTIFICATION_ID = 9999

    private const val MIN_UPDATE_INTERVAL_MS = 400L
    private const val COMPLETE_AUTO_DISMISS_MS = 3000L
    private const val MAX_PREVIEW_CHARS = 90
    private const val MAX_SHORT_CRITICAL_CHARS = 7

    private val accentColor = Color.valueOf(59f / 255f, 130f / 255f, 246f / 255f, 1f).toArgb()
    private val completeColor = Color.valueOf(52f / 255f, 199f / 255f, 89f / 255f, 1f).toArgb()

    private var notificationManager: NotificationManager? = null
    private var appContext: Context? = null

    private var customTitle: String = "LumenFlow"
    private var defaultStatusText: String = "Thinking..."
    private var defaultShortCriticalText: String = "AI"

    private val isRunning = AtomicBoolean(false)
    private val sessionId = AtomicLong(0L)
    private val handler = Handler(Looper.getMainLooper())

    private var lastNotifyElapsedMs = 0L
    private var startedAtWallMs = 0L
    private var pendingUpdateRunnable: Runnable? = null
    private var pendingCancelRunnable: Runnable? = null

    private val whitespaceRegex = Regex("\\s+")
    private val markdownNoiseRegex = Regex("[`*_~#>]+")

    @RequiresApi(Build.VERSION_CODES.O)
    fun initialize(context: Context, notifManager: NotificationManager? = null): Boolean {
        val appCtx = context.applicationContext ?: context
        val manager = notifManager
            ?: appCtx.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return false

        appContext = appCtx
        notificationManager = manager

        /*
         * Android 16+ Live Updates require channel importance > IMPORTANCE_MIN.
         * Keep IMPORTANCE_DEFAULT while disabling sound/vibration so updates stay non-intrusive.
         */
        val channel = NotificationChannel(
            CHANNEL_ID,
            CHANNEL_NAME,
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
        }
        manager.createNotificationChannel(channel)

        val bgChannel = NotificationChannel(
            BACKGROUND_CHANNEL_ID,
            BACKGROUND_CHANNEL_NAME,
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
        }
        manager.createNotificationChannel(bgChannel)
        return true
    }

    private fun ensureReady(context: Context? = null): Pair<Context, NotificationManager>? {
        if (context != null && (appContext == null || notificationManager == null)) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                initialize(context)
            }
        }
        val ctx = appContext ?: return null
        val manager = notificationManager ?: return null
        return ctx to manager
    }

    private fun hasNotificationPermission(context: Context, manager: NotificationManager): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) return false
        }
        return manager.areNotificationsEnabled()
    }

    private fun buildContentIntent(context: Context): PendingIntent? {
        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: return null
        launchIntent.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            context,
            NOTIFICATION_ID,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun sanitizeShortCriticalText(raw: String?, fallback: String): String {
        val candidate = raw?.trim().orEmpty().ifEmpty { fallback.trim() }.ifEmpty { "AI" }
        return if (candidate.length <= MAX_SHORT_CRITICAL_CHARS) {
            candidate
        } else {
            candidate.substring(0, MAX_SHORT_CRITICAL_CHARS)
        }
    }

    private fun formatPreview(raw: String, fallback: String): String {
        val cleaned = raw
            .replace(markdownNoiseRegex, " ")
            .replace(whitespaceRegex, " ")
            .trim()
        if (cleaned.isEmpty()) return fallback
        if (cleaned.length <= MAX_PREVIEW_CHARS) return cleaned
        return "…${cleaned.takeLast(MAX_PREVIEW_CHARS - 1)}"
    }

    private fun estimateProgress(contentLength: Int, isThinking: Boolean): Int {
        if (contentLength <= 0) return 0
        if (isThinking) {
            return (10 + (20.0 * (1.0 - exp(-contentLength / 300.0))).toInt()).coerceIn(10, 30)
        }
        return (20 + (75.0 * (1.0 - exp(-contentLength / 600.0))).toInt()).coerceIn(20, 95)
    }

    private fun buildProgressStyle(
        context: Context,
        progress: Int,
        isIndeterminate: Boolean,
        isComplete: Boolean = false,
    ): ProgressStyle {
        val color = if (isComplete) completeColor else accentColor
        val style = ProgressStyle()
            .addProgressSegment(ProgressStyle.Segment(100).setColor(color))

        if (isIndeterminate) {
            return style.setProgressIndeterminate(true)
        }

        val clamped = if (isComplete) 100 else progress.coerceIn(0, 99)
        return style
            .setStyledByProgress(true)
            .setProgress(clamped)
            .setProgressTrackerIcon(
                IconCompat.createWithResource(context, R.mipmap.ic_launcher_foreground),
            )
    }

    private fun clearPendingCallbacks() {
        pendingUpdateRunnable?.let { handler.removeCallbacks(it) }
        pendingUpdateRunnable = null
        pendingCancelRunnable?.let { handler.removeCallbacks(it) }
        pendingCancelRunnable = null
    }

    private fun postNotification(
        context: Context,
        manager: NotificationManager,
        builder: NotificationCompat.Builder,
    ): Boolean {
        if (!hasNotificationPermission(context, manager)) {
            return false
        }
        return try {
            val notification = builder.build()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
                if (!notification.hasPromotableCharacteristics() && (notification.flags and android.app.Notification.FLAG_ONGOING_EVENT) != 0) {
                    Log.w(TAG, "Live Update notification lacks promotable characteristics")
                }
            }
            manager.notify(NOTIFICATION_ID, notification)
            lastNotifyElapsedMs = SystemClock.elapsedRealtime()
            true
        } catch (e: SecurityException) {
            Log.w(TAG, "Missing notification permission for Live Update", e)
            false
        } catch (e: Exception) {
            Log.w(TAG, "Failed to post Live Update notification", e)
            false
        }
    }

    /**
     * Synchronously marks a Live Update session as active before the foreground
     * service's onStartCommand finishes posting its initial notification,
     * preventing early streaming chunks from being dropped.
     */
    @RequiresApi(Build.VERSION_CODES.BAKLAVA)
    fun prepareSession(
        context: Context,
        title: String? = null,
        statusText: String? = null,
        shortCriticalText: String? = null,
    ) {
        val ctx = context.applicationContext ?: context
        initialize(ctx)
        clearPendingCallbacks()
        sessionId.incrementAndGet()
        isRunning.set(true)
        startedAtWallMs = System.currentTimeMillis()
        lastNotifyElapsedMs = SystemClock.elapsedRealtime()

        customTitle = title?.trim().orEmpty().ifEmpty { "LumenFlow" }
        defaultStatusText = statusText?.trim().orEmpty().ifEmpty { "Thinking..." }
        defaultShortCriticalText = sanitizeShortCriticalText(shortCriticalText, "AI")
    }

    /**
     * Prepares notification state and returns a Notification suitable for
     * [AiGenerationForegroundService] to pass into startForeground().
     * On Android 16+ with [useLiveUpdate] enabled, this returns the full
     * promoted Live Update ProgressStyle notification sharing [NOTIFICATION_ID]
     * so there is never a duplicate notification.
     */
    fun buildForegroundNotification(
        context: Context,
        title: String? = null,
        statusText: String? = null,
        shortCriticalText: String? = null,
        useLiveUpdate: Boolean = false,
    ): android.app.Notification {
        val ctx = context.applicationContext ?: context
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            initialize(ctx)
        }

        val resolvedTitle = title?.trim().orEmpty().ifEmpty { "LumenFlow" }
        val resolvedStatus = statusText?.trim().orEmpty().ifEmpty { "Thinking..." }

        if (useLiveUpdate && Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
            if (!isRunning.get()) {
                prepareSession(
                    context = ctx,
                    title = resolvedTitle,
                    statusText = resolvedStatus,
                    shortCriticalText = shortCriticalText,
                )
            }

            val builder = NotificationCompat.Builder(ctx, CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_lumenflow)
                .setContentTitle(customTitle)
                .setContentText(defaultStatusText)
                .setShortCriticalText(defaultShortCriticalText)
                .setOngoing(true)
                .setRequestPromotedOngoing(true)
                .setOnlyAlertOnce(true)
                .setCategory(NotificationCompat.CATEGORY_PROGRESS)
                .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
                .setWhen(startedAtWallMs)
                .setShowWhen(true)
                .setStyle(buildProgressStyle(ctx, progress = 0, isIndeterminate = true))

            buildContentIntent(ctx)?.let { builder.setContentIntent(it) }
            return builder.build()
        }

        val builder = NotificationCompat.Builder(ctx, BACKGROUND_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_lumenflow)
            .setContentTitle(resolvedTitle)
            .setContentText(resolvedStatus)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)
            .setProgress(0, 0, true)

        buildContentIntent(ctx)?.let { builder.setContentIntent(it) }
        return builder.build()
    }

    @RequiresApi(Build.VERSION_CODES.BAKLAVA)
    fun start(
        context: Context? = null,
        title: String? = null,
        statusText: String? = null,
        shortCriticalText: String? = null,
    ): Boolean {
        val (ctx, manager) = ensureReady(context) ?: return false

        clearPendingCallbacks()
        sessionId.incrementAndGet()
        isRunning.set(true)
        startedAtWallMs = System.currentTimeMillis()

        customTitle = title?.trim().orEmpty().ifEmpty { "LumenFlow" }
        defaultStatusText = statusText?.trim().orEmpty().ifEmpty { "Thinking..." }
        defaultShortCriticalText = sanitizeShortCriticalText(shortCriticalText, "AI")

        val builder = NotificationCompat.Builder(ctx, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_lumenflow)
            .setContentTitle(customTitle)
            .setContentText(defaultStatusText)
            .setShortCriticalText(defaultShortCriticalText)
            .setOngoing(true)
            .setRequestPromotedOngoing(true)
            .setOnlyAlertOnce(true)
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setWhen(startedAtWallMs)
            .setShowWhen(true)
            .setStyle(buildProgressStyle(ctx, progress = 0, isIndeterminate = true))

        buildContentIntent(ctx)?.let { builder.setContentIntent(it) }
        val posted = postNotification(ctx, manager, builder)
        if (!posted) {
            isRunning.set(false)
        }
        return posted
    }

    @RequiresApi(Build.VERSION_CODES.BAKLAVA)
    fun updateContent(
        context: Context? = null,
        content: String,
        isThinking: Boolean = false,
        shortCriticalText: String? = null,
        fallbackText: String? = null,
    ) {
        if (!isRunning.get()) return
        val (ctx, manager) = ensureReady(context) ?: return
        val currentSession = sessionId.get()

        val performUpdate = Runnable {
            if (!isRunning.get() || sessionId.get() != currentSession) return@Runnable
            pendingUpdateRunnable = null

            val fallback = fallbackText?.trim().orEmpty().ifEmpty { defaultStatusText }
            val preview = formatPreview(content, fallback)
            val progress = estimateProgress(content.trim().length, isThinking)
            val isIndeterminate = isThinking && content.trim().isEmpty()
            val chipText = sanitizeShortCriticalText(
                shortCriticalText ?: if (!isThinking && progress > 0) "$progress%" else null,
                defaultShortCriticalText,
            )

            val builder = NotificationCompat.Builder(ctx, CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_lumenflow)
                .setContentTitle(customTitle)
                .setContentText(preview)
                .setShortCriticalText(chipText)
                .setOngoing(true)
                .setRequestPromotedOngoing(true)
                .setOnlyAlertOnce(true)
                .setCategory(NotificationCompat.CATEGORY_PROGRESS)
                .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
                .setWhen(startedAtWallMs)
                .setShowWhen(true)
                .setStyle(buildProgressStyle(ctx, progress = progress, isIndeterminate = isIndeterminate))

            buildContentIntent(ctx)?.let { builder.setContentIntent(it) }
            postNotification(ctx, manager, builder)
        }

        pendingUpdateRunnable?.let { handler.removeCallbacks(it) }
        val elapsedSinceLast = SystemClock.elapsedRealtime() - lastNotifyElapsedMs
        if (elapsedSinceLast >= MIN_UPDATE_INTERVAL_MS) {
            performUpdate.run()
        } else {
            pendingUpdateRunnable = performUpdate
            handler.postDelayed(performUpdate, MIN_UPDATE_INTERVAL_MS - elapsedSinceLast)
        }
    }

    @RequiresApi(Build.VERSION_CODES.BAKLAVA)
    fun complete(
        context: Context? = null,
        title: String? = null,
        content: String? = null,
        shortCriticalText: String? = null,
    ) {
        val (ctx, manager) = ensureReady(context) ?: return
        val wasRunning = isRunning.getAndSet(false)
        clearPendingCallbacks()
        if (!wasRunning) return

        val completedSession = sessionId.get()
        val finalTitle = title?.trim().orEmpty().ifEmpty { customTitle }
        val finalText = formatPreview(content.orEmpty(), defaultStatusText)
        val chipText = sanitizeShortCriticalText(shortCriticalText, "100%")

        val builder = NotificationCompat.Builder(ctx, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_lumenflow)
            .setContentTitle(finalTitle)
            .setContentText(finalText)
            .setShortCriticalText(chipText)
            .setOngoing(false)
            .setRequestPromotedOngoing(false)
            .setAutoCancel(true)
            .setOnlyAlertOnce(true)
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setStyle(buildProgressStyle(ctx, progress = 100, isIndeterminate = false, isComplete = true))

        buildContentIntent(ctx)?.let { builder.setContentIntent(it) }
        postNotification(ctx, manager, builder)

        val dismissRunnable = Runnable {
            pendingCancelRunnable = null
            if (!isRunning.get() && sessionId.get() == completedSession) {
                manager.cancel(NOTIFICATION_ID)
            }
        }
        pendingCancelRunnable = dismissRunnable
        handler.postDelayed(dismissRunnable, COMPLETE_AUTO_DISMISS_MS)
    }

    fun cancel(context: Context? = null) {
        isRunning.set(false)
        sessionId.incrementAndGet()
        clearPendingCallbacks()
        val manager = notificationManager
            ?: context?.applicationContext?.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        manager?.cancel(NOTIFICATION_ID)
    }

    fun isRunning(): Boolean = isRunning.get()

    @RequiresApi(Build.VERSION_CODES.BAKLAVA)
    fun canPostPromotedNotifications(context: Context? = null): Boolean {
        val (ctx, manager) = ensureReady(context) ?: return false
        return hasNotificationPermission(ctx, manager) && manager.canPostPromotedNotifications()
    }
}
