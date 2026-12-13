package me.huanmeng.lumenflow

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.FlutterPlugin.FlutterPluginBinding

class BackgroundExecutionPlugin : FlutterPlugin {
    private var manager: BackgroundExecutionManager? = null

    override fun onAttachedToEngine(binding: FlutterPluginBinding) {
        manager = BackgroundExecutionManager().also {
            it.initialize(binding)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPluginBinding) {
        manager?.dispose()
        manager = null
    }
}
