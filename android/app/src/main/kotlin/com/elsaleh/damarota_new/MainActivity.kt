package com.elsaleh.damarota_new

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.GeneratedPluginRegistrant

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        GeneratedPluginRegistrant.registerWith(flutterEngine)
    }

    // ✅ FIX: Explicitly disable Flutter's automatic deep-link handling.
    // Without this, the Android embedding will read the Intent's URI path
    // (e.g. the "/537" from "damarota://post/537") and try to push it
    // directly as the initial Flutter route — completely bypassing our
    // DynamicLinkService/app_links logic in main.dart, which is what
    // causes "No route define for /537". Returning false here forces
    // Flutter to always launch with its normal default route, and leaves
    // ALL deep-link parsing to app_links + DynamicLinkService as intended.
    override fun shouldHandleDeeplinking(): Boolean {
        return false
    }
}