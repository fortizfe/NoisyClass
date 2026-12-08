package io.github.fortizfe.noisyclass

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Interface rotation for tilting (HU-07), see TiltService.rotationChannel.
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, ScreenRotationStreamHandler.CHANNEL)
            .setStreamHandler(ScreenRotationStreamHandler(this))
    }
}
