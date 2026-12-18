package com.example.sakina

import android.content.Context
import android.graphics.PixelFormat
import android.graphics.Rect
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.DisplayMetrics
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import android.widget.FrameLayout
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterTextureView
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.JSONMethodCodec
import io.flutter.plugin.common.MethodChannel

/**
 * Shows the salawat reminder over other apps.
 *
 * The reminder is drawn by its own Flutter engine running `salawatOverlayMain`
 * (lib/main.dart), so it is the same widget as the in-app preview. The Flutter
 * view always keeps the full screen size, but the window around it shrinks to
 * the region the reminder reports and the view is shifted to match. Touches
 * outside that region reach the app underneath.
 */
object SalawatOverlayWindow {
    // Safety net in case the Dart side never closes the window.
    private const val TIMEOUT_MS = 90_000L

    private var engine: FlutterEngine? = null
    private var flutterView: FlutterView? = null
    private var root: View? = null
    private var params: WindowManager.LayoutParams? = null
    private var windowManager: WindowManager? = null
    private var screen = Rect()
    private val handler = Handler(Looper.getMainLooper())
    private val timeout = Runnable { hide() }

    fun show(context: Context) {
        if (engine != null) return
        val app = context.applicationContext
        val wm = app.getSystemService(WindowManager::class.java)
        screen = screenBounds(wm)

        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)
        val engine = FlutterEngine(app)
        val view = FlutterView(app, FlutterTextureView(app))

        MethodChannel(engine.dartExecutor.binaryMessenger, "sakina/overlay_window").setMethodCallHandler { call, result ->
            when (call.method) {
                "setRegion" -> {
                    setRegion(call.arguments as? Map<*, *>)
                    result.success(null)
                }
                "close" -> {
                    result.success(null)
                    hide()
                }
                else -> result.notImplemented()
            }
        }
        // No activity hosts this engine, so nothing else answers platform calls.
        // The reminder only needs haptics; everything else is acknowledged.
        MethodChannel(engine.dartExecutor.binaryMessenger, "flutter/platform", JSONMethodCodec.INSTANCE)
            .setMethodCallHandler { call, result ->
                if (call.method == "HapticFeedback.vibrate") haptic(view, call.arguments as? String)
                result.success(null)
            }

        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "salawatOverlayMain"),
        )
        view.attachToFlutterEngine(engine)
        engine.lifecycleChannel.appIsResumed()

        val root = InsetsFreezingLayout(app)
        root.addView(view, FrameLayout.LayoutParams(screen.width(), screen.height()))

        @Suppress("DEPRECATION")
        val type = if (Build.VERSION.SDK_INT >= 26) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            WindowManager.LayoutParams.TYPE_PHONE
        }
        val params = WindowManager.LayoutParams(
            screen.width(),
            screen.height(),
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                // Untouchable until the reminder reports its region.
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
                WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            // Android 12+ only lets touches pass through an untouchable overlay
            // at this opacity or below. Nothing is drawn yet, so it isn't visible.
            alpha = 0.8f
            if (Build.VERSION.SDK_INT >= 30) {
                fitInsetsTypes = 0
                layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
            } else if (Build.VERSION.SDK_INT >= 28) {
                layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }

        try {
            wm.addView(root, params)
        } catch (e: RuntimeException) {
            // Permission revoked between the check and now.
            view.detachFromFlutterEngine()
            engine.destroy()
            return
        }
        this.engine = engine
        this.flutterView = view
        this.root = root
        this.params = params
        this.windowManager = wm
        handler.postDelayed(timeout, TIMEOUT_MS)
    }

    /** [region] is in physical pixels (`left`, `top`, `width`, `height`); null means the whole screen. */
    private fun setRegion(region: Map<*, *>?) {
        val params = params ?: return
        val view = flutterView ?: return
        fun px(key: String) = (region?.get(key) as? Number)?.toInt() ?: 0
        val r = if (region == null) {
            Rect(screen)
        } else {
            Rect(px("left"), px("top"), px("left") + px("width"), px("top") + px("height")).apply {
                if (!intersect(screen)) set(0, 0, 1, 1)
            }
        }
        params.flags = params.flags and WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE.inv()
        params.alpha = 1f
        params.x = r.left
        params.y = r.top
        params.width = r.width()
        params.height = r.height()
        view.translationX = -r.left.toFloat()
        view.translationY = -r.top.toFloat()
        windowManager?.updateViewLayout(root, params)
    }

    fun hide() {
        handler.removeCallbacks(timeout)
        root?.let { runCatching { windowManager?.removeViewImmediate(it) } }
        flutterView?.detachFromFlutterEngine()
        engine?.destroy()
        engine = null
        flutterView = null
        root = null
        params = null
        windowManager = null
    }

    private fun screenBounds(wm: WindowManager): Rect {
        if (Build.VERSION.SDK_INT >= 30) return Rect(wm.maximumWindowMetrics.bounds)
        val metrics = DisplayMetrics()
        @Suppress("DEPRECATION")
        wm.defaultDisplay.getRealMetrics(metrics)
        return Rect(0, 0, metrics.widthPixels, metrics.heightPixels)
    }

    /** Same mapping as Flutter's own platform plugin. */
    private fun haptic(view: View, type: String?) {
        val constant = when (type) {
            "HapticFeedbackType.lightImpact" -> HapticFeedbackConstants.VIRTUAL_KEY
            "HapticFeedbackType.mediumImpact" -> HapticFeedbackConstants.KEYBOARD_TAP
            "HapticFeedbackType.heavyImpact" -> HapticFeedbackConstants.CONTEXT_CLICK
            "HapticFeedbackType.selectionClick" -> HapticFeedbackConstants.CLOCK_TICK
            else -> HapticFeedbackConstants.LONG_PRESS
        }
        view.performHapticFeedback(constant)
    }

    /**
     * Keeps handing Flutter the insets it got while the window covered the
     * whole screen. Once the window shrinks it no longer overlaps the system
     * bars, and new insets would shift the reminder's layout.
     */
    private class InsetsFreezingLayout(context: Context) : FrameLayout(context) {
        private var fullScreenInsets: WindowInsets? = null

        override fun dispatchApplyWindowInsets(insets: WindowInsets): WindowInsets {
            val frozen = fullScreenInsets ?: insets.also { fullScreenInsets = it }
            return super.dispatchApplyWindowInsets(frozen)
        }
    }
}
