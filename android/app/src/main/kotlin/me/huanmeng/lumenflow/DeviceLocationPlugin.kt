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
            .coerceIn(2_000L, 20_000L)

        if (pendingResult != null) {
            result.success(
                mapOf(
                    "status" to "unavailable",
                    "reason" to "Another location request is already in progress",
                ),
            )
            return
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

        if (hasLocationPermission(context)) {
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

        ActivityCompat.requestPermissions(
            currentActivity,
            arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION),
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
            (context != null && hasLocationPermission(context))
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

    private fun hasLocationPermission(context: Context): Boolean {
        return ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED ||
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.ACCESS_FINE_LOCATION,
            ) == PackageManager.PERMISSION_GRANTED
    }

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
        val freshLastKnown = findFreshLastKnownLocation(manager)
        if (freshLastKnown != null) {
            completeWithLocation(freshLastKnown)
            return
        }

        val provider = pickBestEnabledProvider(manager)
        if (provider == null) {
            completePending(
                mapOf(
                    "status" to "disabled",
                    "reason" to "No enabled location provider available",
                ),
            )
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val cancelSignal = CancellationSignal()
            val timeoutTask = Runnable {
                cancelSignal.cancel()
                completePending(
                    mapOf(
                        "status" to "timeout",
                        "reason" to "Timed out waiting for Android location fix",
                    ),
                )
            }
            mainHandler.postDelayed(timeoutTask, timeoutMs)
            try {
                manager.getCurrentLocation(
                    provider,
                    cancelSignal,
                    context.mainExecutor,
                ) { location ->
                    mainHandler.removeCallbacks(timeoutTask)
                    if (location != null) {
                        completeWithLocation(location)
                    } else {
                        completePending(
                            mapOf(
                                "status" to "unavailable",
                                "reason" to "Location provider returned null",
                            ),
                        )
                    }
                }
            } catch (e: Throwable) {
                mainHandler.removeCallbacks(timeoutTask)
                completePending(
                    mapOf(
                        "status" to "unavailable",
                        "reason" to (e.message ?: "Location request failed"),
                    ),
                )
            }
            return
        }

        // Android 10 (API 29) 兼容路径
        var listener: LocationListener? = null
        val timeoutTask = Runnable {
            listener?.let {
                try {
                    manager.removeUpdates(it)
                } catch (_: Throwable) {
                }
            }
            completePending(
                mapOf(
                    "status" to "timeout",
                    "reason" to "Timed out waiting for Android location fix",
                ),
            )
        }
        listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                mainHandler.removeCallbacks(timeoutTask)
                try {
                    manager.removeUpdates(this)
                } catch (_: Throwable) {
                }
                completeWithLocation(location)
            }

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
            override fun onProviderEnabled(provider: String) {}
            override fun onProviderDisabled(provider: String) {}
        }
        mainHandler.postDelayed(timeoutTask, timeoutMs)
        try {
            @Suppress("DEPRECATION")
            manager.requestSingleUpdate(provider, listener, Looper.getMainLooper())
        } catch (e: Throwable) {
            mainHandler.removeCallbacks(timeoutTask)
            completePending(
                mapOf(
                    "status" to "unavailable",
                    "reason" to (e.message ?: "Location request failed"),
                ),
            )
        }
    }

    @SuppressLint("MissingPermission")
    private fun findFreshLastKnownLocation(manager: LocationManager): Location? {
        val now = System.currentTimeMillis()
        val maxAgeMs = 15 * 60 * 1000L
        var best: Location? = null
        val candidates = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                add(LocationManager.FUSED_PROVIDER)
            }
            add(LocationManager.NETWORK_PROVIDER)
            add(LocationManager.GPS_PROVIDER)
            add(LocationManager.PASSIVE_PROVIDER)
        }
        for (provider in candidates) {
            try {
                val loc = manager.getLastKnownLocation(provider) ?: continue
                if (now - loc.time > maxAgeMs) continue
                if (best == null || loc.time > best.time) {
                    best = loc
                }
            } catch (_: Throwable) {
            }
        }
        return best
    }

    private fun pickBestEnabledProvider(manager: LocationManager): String? {
        val candidates = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                add(LocationManager.FUSED_PROVIDER)
            }
            add(LocationManager.NETWORK_PROVIDER)
            add(LocationManager.GPS_PROVIDER)
        }
        for (provider in candidates) {
            try {
                if (manager.isProviderEnabled(provider)) {
                    return provider
                }
            } catch (_: Throwable) {
            }
        }
        return null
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
