package me.huanmeng.lumenflow

import android.content.Context
import android.net.ConnectivityManager
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class SystemProxyPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null
    private var applicationContext: Context? = null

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
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "getSystemProxy") {
            result.success(readSystemProxy())
        } else {
            result.notImplemented()
        }
    }

    private fun readSystemProxy(): Map<String, Any?> {
        val context = applicationContext
        if (context != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                val cm =
                    context.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
                val proxyInfo = cm?.defaultProxy
                val host = proxyInfo?.host?.trim().orEmpty()
                val port = proxyInfo?.port ?: -1
                if (host.isNotEmpty() && port in 1..65535) {
                    val endpoint = formatHostPort(host, port)
                    val bypass = proxyInfo?.exclusionList?.toList()?.filter { it.isNotBlank() }
                        ?: emptyList()
                    return mapOf(
                        "httpProxy" to endpoint,
                        "httpsProxy" to endpoint,
                        "bypass" to bypass,
                    )
                }
            } catch (_: Throwable) {
                // 回退至 JVM 系统属性。
            }
        }

        val httpHost = System.getProperty("http.proxyHost")?.trim().orEmpty()
        val httpPort = System.getProperty("http.proxyPort")?.trim()?.toIntOrNull() ?: -1
        val httpsHost = System.getProperty("https.proxyHost")?.trim().orEmpty()
        val httpsPort = System.getProperty("https.proxyPort")?.trim()?.toIntOrNull() ?: -1

        val httpProxy = if (httpHost.isNotEmpty() && httpPort in 1..65535) {
            formatHostPort(httpHost, httpPort)
        } else {
            ""
        }
        val httpsProxy = if (httpsHost.isNotEmpty() && httpsPort in 1..65535) {
            formatHostPort(httpsHost, httpsPort)
        } else {
            httpProxy
        }
        val nonProxy = System.getProperty("http.nonProxyHosts")?.trim().orEmpty()
        val bypass = if (nonProxy.isEmpty()) {
            emptyList()
        } else {
            nonProxy.split('|', ',', ';').map { it.trim() }.filter { it.isNotEmpty() }
        }

        return mapOf(
            "httpProxy" to httpProxy,
            "httpsProxy" to httpsProxy,
            "bypass" to bypass,
        )
    }

    private fun formatHostPort(host: String, port: Int): String {
        val formattedHost = if (host.contains(':') && !host.startsWith('[')) {
            "[$host]"
        } else {
            host
        }
        return "$formattedHost:$port"
    }

    companion object {
        private const val CHANNEL_NAME = "me.huanmeng.lumenflow/system_proxy"
    }
}
