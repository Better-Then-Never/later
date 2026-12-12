package com.btn.later

import android.content.Context
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * What each camera of the phone sees: its focal length and sensor size, by
 * camera id. The camera plugin lists the cameras but not their lenses, so
 * the capsule camera could not tell the wide one from the main one. Dart
 * side: CameraLenses (lib/features/capsules/camera/camera_lenses.dart).
 */
class LensChannel(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "later.app/camera")

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "lenses" -> try {
                result.success(lenses())
            } catch (e: Exception) {
                result.error("lenses_failed", e.message, null)
            }
            else -> result.notImplemented()
        }
    }

    private fun lenses(): List<Map<String, Any>> {
        val manager = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
        val out = mutableListOf<Map<String, Any>>()
        for (id in manager.cameraIdList) {
            val c = manager.getCameraCharacteristics(id)
            val focal = c.get(CameraCharacteristics.LENS_INFO_AVAILABLE_FOCAL_LENGTHS)
                ?.minOrNull() ?: continue
            val sensor = c.get(CameraCharacteristics.SENSOR_INFO_PHYSICAL_SIZE) ?: continue
            val facing = when (c.get(CameraCharacteristics.LENS_FACING)) {
                CameraCharacteristics.LENS_FACING_BACK -> "back"
                CameraCharacteristics.LENS_FACING_FRONT -> "front"
                else -> "external"
            }
            out.add(
                mapOf(
                    "id" to id,
                    "facing" to facing,
                    "focal" to focal.toDouble(),
                    "sensorWidth" to sensor.width.toDouble(),
                    "sensorHeight" to sensor.height.toDouble(),
                ),
            )
        }
        return out
    }
}
