package io.github.fortizfe.noisyclass

import android.app.Activity
import android.content.Context
import android.hardware.display.DisplayManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.Display
import io.flutter.plugin.common.EventChannel

/**
 * Sends the quarter turns (0–3) of the interface from the device's natural
 * orientation, `Display.getRotation()`, on listen and on every change. The
 * display listener also sees 180° turns, which fire no configuration change.
 * No permission needed.
 */
class ScreenRotationStreamHandler(private val activity: Activity) : EventChannel.StreamHandler {
    private val displayManager =
        activity.getSystemService(Context.DISPLAY_SERVICE) as DisplayManager
    private var listener: DisplayManager.DisplayListener? = null
    private var lastRotation = -1

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        lastRotation = -1
        emitIfChanged(events)
        val displayListener = object : DisplayManager.DisplayListener {
            override fun onDisplayChanged(displayId: Int) {
                if (displayId == currentDisplay()?.displayId) emitIfChanged(events)
            }

            override fun onDisplayAdded(displayId: Int) = Unit

            override fun onDisplayRemoved(displayId: Int) = Unit
        }
        listener = displayListener
        displayManager.registerDisplayListener(displayListener, Handler(Looper.getMainLooper()))
    }

    override fun onCancel(arguments: Any?) {
        listener?.let(displayManager::unregisterDisplayListener)
        listener = null
    }

    private fun emitIfChanged(events: EventChannel.EventSink) {
        val rotation = currentDisplay()?.rotation ?: return
        if (rotation == lastRotation) return
        lastRotation = rotation
        events.success(rotation)
    }

    private fun currentDisplay(): Display? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            activity.display
        } else {
            @Suppress("DEPRECATION")
            activity.windowManager.defaultDisplay
        }

    companion object {
        const val CHANNEL = "io.github.fortizfe.noisyclass/screen_rotation"
    }
}
