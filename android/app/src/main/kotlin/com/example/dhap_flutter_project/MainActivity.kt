package com.example.dhap_flutter_project

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.net.Uri
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.media"
    private var pendingResult: MethodChannel.Result? = null

    private val REQUEST_IMAGE_CAPTURE = 1
    private val REQUEST_VIDEO_CAPTURE = 2
    private val REQUEST_PICK_IMAGE = 3
    private val REQUEST_CAMERA_PERMISSION = 100

    // The camera launch deferred until the CAMERA permission is granted.
    private var pendingCameraAction: (() -> Unit)? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            // Reject a new request while one is still in flight; overwriting
            // pendingResult would orphan the first call's reply.
            if (pendingResult != null) {
                result.error("IN_PROGRESS", "Another media request is already in progress", null)
                return@setMethodCallHandler
            }
            pendingResult = result
            when (call.method) {
                "captureImage" -> withCameraPermission { launchImageCapture() }
                "recordVideo" -> withCameraPermission { launchVideoCapture() }
                "pickFromGallery" -> pickMediaFromGallery()
                else -> {
                    pendingResult = null
                    result.notImplemented()
                }
            }
        }
    }

    /** Replies to the Flutter side exactly once, then clears the pending result. */
    private fun finishWithSuccess(value: String?) {
        pendingResult?.success(value)
        pendingResult = null
    }

    private fun finishWithError(code: String, message: String) {
        pendingResult?.error(code, message, null)
        pendingResult = null
    }

    private fun withCameraPermission(action: () -> Unit) {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA)
            == PackageManager.PERMISSION_GRANTED) {
            action()
        } else {
            pendingCameraAction = action
            ActivityCompat.requestPermissions(
                this, arrayOf(Manifest.permission.CAMERA), REQUEST_CAMERA_PERMISSION
            )
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_CAMERA_PERMISSION) {
            val action = pendingCameraAction
            pendingCameraAction = null
            if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                action?.invoke()
            } else {
                finishWithError("PERMISSION_DENIED", "Camera permission was denied")
            }
        }
    }

    private fun launchImageCapture() {
        try {
            startActivityForResult(
                Intent(android.provider.MediaStore.ACTION_IMAGE_CAPTURE),
                REQUEST_IMAGE_CAPTURE
            )
        } catch (e: Exception) {
            finishWithError("LAUNCH_FAILED", e.message ?: "Could not open the camera")
        }
    }

    private fun launchVideoCapture() {
        try {
            startActivityForResult(
                Intent(android.provider.MediaStore.ACTION_VIDEO_CAPTURE),
                REQUEST_VIDEO_CAPTURE
            )
        } catch (e: Exception) {
            finishWithError("LAUNCH_FAILED", e.message ?: "Could not open the camera")
        }
    }

    private fun pickMediaFromGallery() {
        try {
            val pickIntent = Intent(Intent.ACTION_PICK)
            pickIntent.type = "*/*"
            pickIntent.putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/*", "video/*"))
            startActivityForResult(pickIntent, REQUEST_PICK_IMAGE)
        } catch (e: Exception) {
            finishWithError("LAUNCH_FAILED", e.message ?: "Could not open the gallery")
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (resultCode != Activity.RESULT_OK) {
            finishWithSuccess(null)
            return
        }

        when (requestCode) {
            REQUEST_IMAGE_CAPTURE -> {
                val bitmap = data?.extras?.get("data") as? Bitmap
                if (bitmap == null) {
                    finishWithSuccess(null)
                    return
                }
                val file = File(cacheDir, "captured_image_${System.currentTimeMillis()}.jpg")
                file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.JPEG, 100, it) }
                finishWithSuccess(file.absolutePath)
            }

            REQUEST_VIDEO_CAPTURE -> {
                val videoFile = data?.data?.let { uri -> copyUriToCache(uri, "captured_video", "mp4") }
                finishWithSuccess(videoFile?.absolutePath)
            }

            REQUEST_PICK_IMAGE -> {
                val imageFile = data?.data?.let { uri -> copyUriToCache(uri, "picked_image", "jpg") }
                finishWithSuccess(imageFile?.absolutePath)
            }

            else -> finishWithSuccess(null)
        }
    }

    private fun copyUriToCache(uri: Uri, prefix: String, ext: String): File? {
        val tempFile = File(cacheDir, "${prefix}_${System.currentTimeMillis()}.$ext")
        return contentResolver.openInputStream(uri)?.use { input ->
            tempFile.outputStream().use { output -> input.copyTo(output) }
            tempFile
        }
    }
}