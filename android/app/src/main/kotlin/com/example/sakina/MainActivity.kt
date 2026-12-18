package com.example.sakina

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingOverlayResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // See lib/services/system_overlay.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sakina/overlay").setMethodCallHandler { call, result ->
            when (call.method) {
                "canDraw" -> result.success(Settings.canDrawOverlays(this))
                "requestPermission" -> requestOverlayPermission(result)
                "schedule" -> {
                    SalawatReminders.save(
                        this,
                        slots = call.argument<List<Int>>("slots") ?: emptyList(),
                        title = call.argument<String>("title") ?: "",
                        body = call.argument<String>("body") ?: "",
                        channelId = call.argument<String>("channelId") ?: "salawat",
                        channelName = call.argument<String>("channelName") ?: "",
                        sound = call.argument<Boolean>("sound") ?: true,
                        vibration = call.argument<Boolean>("vibration") ?: true,
                    )
                    SalawatReminders.scheduleNext(this)
                    result.success(null)
                }
                "cancel" -> {
                    SalawatReminders.clear(this)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Opens "Display over other apps" for this app; answers once the user comes back. */
    private fun requestOverlayPermission(result: MethodChannel.Result) {
        if (Settings.canDrawOverlays(this)) {
            result.success(true)
            return
        }
        pendingOverlayResult?.success(false)
        pendingOverlayResult = result
        @Suppress("DEPRECATION")
        startActivityForResult(
            Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")),
            REQUEST_OVERLAY,
        )
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQUEST_OVERLAY) {
            // The settings page returns no result code; read the permission itself.
            pendingOverlayResult?.success(Settings.canDrawOverlays(this))
            pendingOverlayResult = null
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    private companion object {
        const val REQUEST_OVERLAY = 4201
    }
}
