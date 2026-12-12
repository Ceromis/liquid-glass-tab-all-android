// Adapted for Liquid Glass Tab All Android from AdGuard Home Manager (Mod). See NOTICE.
package dev.ceromis.liquid_glass_tab_all_android

import android.content.Context
import android.hardware.display.DisplayManager
import android.view.Display
import io.flutter.embedding.engine.plugins.FlutterPlugin
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.Surface
import io.flutter.plugin.common.EventChannel
import kotlin.math.PI
import kotlin.math.atan2
import kotlin.math.roundToInt

class LiquidGlassTabPlugin : FlutterPlugin {
    private var channel: EventChannel? = null
    private var tilt: NavLightTilt? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        tilt = NavLightTilt(binding.applicationContext)
        channel = EventChannel(binding.binaryMessenger, "dev.ceromis.liquid_glass_tab_all_android/tilt")
        channel?.setStreamHandler(tilt)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setStreamHandler(null)
        tilt?.onCancel(null)
        channel = null
        tilt = null
    }
}

private class NavLightTilt(context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val displays = context.getSystemService(DisplayManager::class.java)
    private val manager = context.getSystemService(SensorManager::class.java)
    private val sensor = manager?.getDefaultSensor(Sensor.TYPE_GRAVITY)
        ?: manager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
    private var sink: EventChannel.EventSink? = null
    private var lastStep: Int? = null
    private var smoothedX: Double? = null
    private var smoothedY: Double? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        lastStep = null
        start()
    }

    override fun onCancel(arguments: Any?) {
        manager?.unregisterListener(this)
        sink = null
    }

    private fun start() {
        val source = sensor ?: return
        manager?.registerListener(this, source, SensorManager.SENSOR_DELAY_UI)
    }

    @Suppress("DEPRECATION")
    override fun onSensorChanged(event: SensorEvent) {
        val rawX = event.values[0].toDouble()
        val rawY = event.values[1].toDouble()
        val x = if (event.sensor.type == Sensor.TYPE_ACCELEROMETER)
            smoothedX?.let { it + 0.22 * (rawX - it) } ?: rawX else rawX
        val y = if (event.sensor.type == Sensor.TYPE_ACCELEROMETER)
            smoothedY?.let { it + 0.22 * (rawY - it) } ?: rawY else rawY
        smoothedX = x
        smoothedY = y
        val angle = if (x * x + y * y < 1.0) {
            -PI / 2
        } else {
            when (displays?.getDisplay(Display.DEFAULT_DISPLAY)?.rotation) {
                Surface.ROTATION_90 -> atan2(x, y)
                Surface.ROTATION_180 -> atan2(y, -x)
                Surface.ROTATION_270 -> atan2(-x, -y)
                else -> atan2(-y, x)
            }
        }
        val stepSize = PI / 60
        val step = (angle / stepSize).roundToInt()
        if (step == lastStep) return
        lastStep = step
        sink?.success(step * stepSize)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
}
