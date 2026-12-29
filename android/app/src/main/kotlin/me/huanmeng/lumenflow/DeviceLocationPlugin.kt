package me.huanmeng.lumenflow

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

class DeviceLocationPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.RequestPermissionsResultListener {

    private var channel: MethodChannel? = null
    private var applicationContext: Context? = null
    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null

    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingResult: MethodChannel.Result? = null
    private var pendingTimeoutMs: Long = 10_000L
    private var activeCleanup: (() -> Unit)? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        applicationContext = null
        completePending(mapOf("status" to "unavailable", "reason" to "Plugin detached"))
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding?.removeRequestPermissionsResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeRequestPermissionsResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "getCurrentPosition") {
            result.notImplemented()
            return
        }
        val timeoutMs = (call.argument<Number>("timeoutMs")?.toLong() ?: 10_000L)
            .coerceIn(3_000L, 25_000L)

        // 若上一次请求残留未结束，先清理并替换，避免后续永远被锁死
        if (pendingResult != null) {
            completePending(
                mapOf(
                    "status" to "unavailable",
                    "reason" to "Superseded by a newer location request",
                ),
            )
        }

        val context = applicationContext
        if (context == null) {
            result.success(
                mapOf(
                    "status" to "unavailable",
                    "reason" to "Application context unavailable",
                ),
            )
            return
        }

        pendingResult = result
        pendingTimeoutMs = timeoutMs

        if (hasAnyLocationPermission(context)) {
            fetchCurrentLocation(context, timeoutMs)
            return
        }

        val currentActivity = activity
        if (currentActivity == null) {
            completePending(
                mapOf(
                    "status" to "denied",
                    "reason" to "No foreground Activity to request location permission",
                ),
            )
            return
        }

        // 同时申请 COARSE + FINE：Android 12+ 会在同一系统弹窗里允许用户自由选择「大致」或「精确」，
        // 只要授予任意一项即可继续定位。
        ActivityCompat.requestPermissions(
            currentActivity,
            arrayOf(
                Manifest.permission.ACCESS_COARSE_LOCATION,
                Manifest.permission.ACCESS_FINE_LOCATION,
            ),
            REQUEST_LOCATION_PERMISSION,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_LOCATION_PERMISSION) {
            return false
        }
        val context = applicationContext
        val granted = grantResults.any { it == PackageManager.PERMISSION_GRANTED } ||
            (context != null && hasAnyLocationPermission(context))
        if (!granted || context == null) {
            completePending(
                mapOf(
                    "status" to "denied",
                    "reason" to "User denied location permission",
                ),
            )
            return true
        }
        fetchCurrentLocation(context, pendingTimeoutMs)
        return true
    }

    private fun hasCoarsePermission(context: Context): Boolean =
        ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED

    private fun hasFinePermission(context: Context): Boolean =
        ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.ACCESS_FINE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED

    private fun hasAnyLocationPermission(context: Context): Boolean =
        hasCoarsePermission(context) || hasFinePermission(context)

    @SuppressLint("MissingPermission")
    private fun fetchCurrentLocation(context: Context, timeoutMs: Long) {
        val manager = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if (manager == null) {
            completePending(
                mapOf(
                    "status" to "unavailable",
                    "reason" to "LocationManager unavailable",
                ),
            )
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && !manager.isLocationEnabled) {
            completePending(
                mapOf(
                    "status" to "disabled",
                    "reason" to "System location services are turned off",
                ),
            )
            return
        }

        // 1. 优先复用 15 分钟内的新鲜缓存位置，秒级返回
        val freshLastKnown = findBestLastKnownLocation(manager, maxAgeMs = 15 * 60 * 1000L)
        if (freshLastKnown != null) {
            completeWithLocation(freshLastKnown)
            return
        }

        // 2. 收集全部可用定位提供者并发竞速（解决国产 ROM 上单一 fused 返回 null 或室内 GPS 超时问题）
        val providers = collectEnabledProviders(manager, allowGps = hasFinePermission(context))
        if (providers.isEmpty()) {
            val staleFallback = findBestLastKnownLocation(manager, maxAgeMs = 24 * 60 * 60 * 1000L)
            if (staleFallback != null) {
                completeWithLocation(staleFallback)
                return
            }
            completePending(
                mapOf(
                    "status" to "disabled",
                    "reason" to "No enabled location provider available",
                ),
            )
            return
        }

        val cancelSignals = mutableListOf<CancellationSignal>()
        val listeners = mutableListOf<LocationListener>()
        val failureNotes = mutableListOf<String>()
        var remaining = providers.size
        var settled = false

        fun cleanupAll() {
            for (signal in cancelSignals) {
                try {
                    signal.cancel()
                } catch (_: Throwable) {
                }
            }
            cancelSignals.clear()
            for (listener in listeners) {
                try {
                    manager.removeUpdates(listener)
                } catch (_: Throwable) {
                }
            }
            listeners.clear()
        }

        fun finishWithFallbackOrError(defaultStatus: String, defaultReason: String) {
            if (settled) return
            settled = true
            cleanupAll()
            // 所有实时提供者均无结果时，再尝试 24 小时内的最近一次系统已知位置
            val fallbackLastKnown = findBestLastKnownLocation(manager, maxAgeMs = 24 * 60 * 60 * 1000L)
            if (fallbackLastKnown != null) {
                completeWithLocation(fallbackLastKnown)
                return
            }
            val detail = if (failureNotes.isNotEmpty()) {
                "$defaultReason (${failureNotes.joinToString("; ")})"
            } else {
                defaultReason
            }
            completePending(
                mapOf(
                    "status" to defaultStatus,
                    "reason" to detail,
                ),
            )
        }

        val timeoutTask = Runnable {
            finishWithFallbackOrError(
                defaultStatus = "timeout",
                defaultReason = "Timed out waiting for Android location fix",
            )
        }

        activeCleanup = {
            settled = true
            mainHandler.removeCallbacks(timeoutTask)
            cleanupAll()
        }

        mainHandler.postDelayed(timeoutTask, timeoutMs)

        fun onProviderResult(provider: String, location: Location?, errorMessage: String?) {
            if (settled) return
            if (location != null) {
                settled = true
                mainHandler.removeCallbacks(timeoutTask)
                cleanupAll()
                completeWithLocation(location)
                return
            }
            failureNotes.add("$provider:${errorMessage ?: "null"}")
            remaining--
            if (remaining <= 0) {
                mainHandler.removeCallbacks(timeoutTask)
                finishWithFallbackOrError(
                    defaultStatus = "unavailable",
                    defaultReason = "All Android location providers returned no fix",
                )
            }
        }

        for (provider in providers) {
            if (settled) break
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val signal = CancellationSignal()
                cancelSignals.add(signal)
                try {
                    manager.getCurrentLocation(
                        provider,
                        signal,
                        context.mainExecutor,
                    ) { location ->
                        onProviderResult(provider, location, null)
                    }
                } catch (e: Throwable) {
                    onProviderResult(provider, null, e.message ?: e.javaClass.simpleName)
                }
            } else {
                val listener = object : LocationListener {
                    override fun onLocationChanged(location: Location) {
                        onProviderResult(provider, location, null)
                    }

                    @Deprecated("Deprecated in Java")
                    override fun onStatusChanged(p: String?, status: Int, extras: Bundle?) {}
                    override fun onProviderEnabled(p: String) {}
                    override fun onProviderDisabled(p: String) {}
                }
                listeners.add(listener)
                try {
                    @Suppress("DEPRECATION")
                    manager.requestSingleUpdate(provider, listener, Looper.getMainLooper())
                } catch (e: Throwable) {
                    onProviderResult(provider, null, e.message ?: e.javaClass.simpleName)
                }
            }
        }
    }

    @SuppressLint("MissingPermission")
    private fun findBestLastKnownLocation(
        manager: LocationManager,
        maxAgeMs: Long,
    ): Location? {
        val nowWall = System.currentTimeMillis()
        val nowElapsedNanos = SystemClock.elapsedRealtimeNanos()
        var best: Location? = null
        var bestAgeMs = Long.MAX_VALUE

        val candidates = linkedSetOf<String>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            candidates.add(LocationManager.FUSED_PROVIDER)
        }
        candidates.add(LocationManager.NETWORK_PROVIDER)
        candidates.add(LocationManager.GPS_PROVIDER)
        candidates.add(LocationManager.PASSIVE_PROVIDER)
        try {
            candidates.addAll(manager.allProviders)
        } catch (_: Throwable) {
        }

        for (provider in candidates) {
            try {
                val loc = manager.getLastKnownLocation(provider) ?: continue
                val ageMs = computeLocationAgeMs(loc, nowWall, nowElapsedNanos)
                if (ageMs < 0 || ageMs > maxAgeMs) continue
                if (best == null || ageMs < bestAgeMs) {
                    best = loc
                    bestAgeMs = ageMs
                }
            } catch (_: Throwable) {
            }
        }
        return best
    }

    private fun computeLocationAgeMs(
        loc: Location,
        nowWallMs: Long,
        nowElapsedNanos: Long,
    ): Long {
        val elapsedNanos = loc.elapsedRealtimeNanos
        if (elapsedNanos > 0L && nowElapsedNanos >= elapsedNanos) {
            return (nowElapsedNanos - elapsedNanos) / 1_000_000L
        }
        return (nowWallMs - loc.time).coerceAtLeast(0L)
    }

    private fun collectEnabledProviders(
        manager: LocationManager,
        allowGps: Boolean,
    ): List<String> {
        val ordered = linkedSetOf<String>()
        // 优先把 NETWORK_PROVIDER 放在前面（室内最稳），并与 FUSED / GPS 并发竞速
        ordered.add(LocationManager.NETWORK_PROVIDER)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            ordered.add(LocationManager.FUSED_PROVIDER)
        }
        if (allowGps) {
            ordered.add(LocationManager.GPS_PROVIDER)
        }
        return ordered.filter { provider ->
            try {
                manager.isProviderEnabled(provider)
            } catch (_: Throwable) {
                false
            }
        }
    }

    private fun completeWithLocation(location: Location) {
        completePending(
            mapOf(
                "status" to "ok",
                "latitude" to location.latitude,
                "longitude" to location.longitude,
                "accuracyMeters" to location.accuracy.toDouble(),
                "provider" to "android_${location.provider ?: "location_manager"}",
            ),
        )
    }

    private fun completePending(payload: Map<String, Any?>) {
        activeCleanup?.invoke()
        activeCleanup = null
        val result = pendingResult ?: return
        pendingResult = null
        mainHandler.post {
            try {
                result.success(payload)
            } catch (_: Throwable) {
            }
        }
    }

    companion object {
        private const val CHANNEL_NAME = "me.huanmeng.lumenflow/device_location"
        private const val REQUEST_LOCATION_PERMISSION = 42081
    }
}
