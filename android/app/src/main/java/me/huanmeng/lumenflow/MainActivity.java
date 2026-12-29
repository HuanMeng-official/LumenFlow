package me.huanmeng.lumenflow;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;

public class MainActivity extends FlutterActivity {
    @Override
    public void configureFlutterEngine(FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        flutterEngine.getPlugins().add(new me.huanmeng.lumenflow.LiveUpdatePlugin());
        flutterEngine.getPlugins().add(new me.huanmeng.lumenflow.BackgroundExecutionPlugin());
        flutterEngine.getPlugins().add(new me.huanmeng.lumenflow.SystemProxyPlugin());
        flutterEngine.getPlugins().add(new me.huanmeng.lumenflow.DeviceLocationPlugin());
    }
}
