package com.example.e_commerce_app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlin.concurrent.thread
import kotlin.math.roundToInt

class MainActivity : FlutterActivity() {
    private var pendingPhoto: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zayra/profile_photo")
            .setMethodCallHandler { call, result ->
                if (call.method == "pick") {
                    openPhotoPicker(result)
                } else {
                    result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION")
    private fun openPhotoPicker(result: MethodChannel.Result) {
        if (pendingPhoto != null) {
            result.error("photo_picker_busy", "The photo picker is already open.", null)
            return
        }
        pendingPhoto = result
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                try {
                    val picker = Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*")
                    startActivityForResult(picker, PHOTO_REQUEST)
                    return
                } catch (_: ActivityNotFoundException) {
                    // Some devices only provide the document picker.
                }
            }
            val picker = Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("image/*")
            startActivityForResult(picker, PHOTO_REQUEST)
        } catch (_: ActivityNotFoundException) {
            pendingPhoto = null
            result.error("photo_picker_unavailable", "No photo picker is available.", null)
        }
    }

    @Deprecated("FlutterActivity receives activity results through this method.")
    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PHOTO_REQUEST) return
        val result = pendingPhoto ?: return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pendingPhoto = null
            result.success(null)
            return
        }
        thread {
            val bytes = runCatching { readAvatarPng(uri) }.getOrNull()
            runOnUiThread {
                pendingPhoto = null
                if (bytes != null) {
                    result.success(bytes)
                } else {
                    result.error("photo_unreadable", "The selected image could not be opened.", null)
                }
            }
        }
    }

    private fun readAvatarPng(uri: Uri): ByteArray {
        val avatar = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            ImageDecoder.decodeBitmap(ImageDecoder.createSource(contentResolver, uri)) { decoder, info, _ ->
                val scale = minOf(1f, AVATAR_SIDE.toFloat() / maxOf(info.size.width, info.size.height))
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                decoder.setTargetSize(
                    maxOf(1, (info.size.width * scale).roundToInt()),
                    maxOf(1, (info.size.height * scale).roundToInt()),
                )
            }
        } else {
            decodeLegacyAvatar(uri)
        }
        return ByteArrayOutputStream().use { output ->
            if (!avatar.compress(Bitmap.CompressFormat.PNG, 100, output)) {
                throw IOException("Could not encode the profile photo.")
            }
            output.toByteArray()
        }
    }

    private fun decodeLegacyAvatar(uri: Uri): Bitmap {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
        val scaleFactor = maxOf(bounds.outWidth, bounds.outHeight) / AVATAR_SIDE
        val options = BitmapFactory.Options().apply {
            inSampleSize = Integer.highestOneBit(scaleFactor).coerceAtLeast(1)
        }
        val bitmap = contentResolver.openInputStream(uri)?.use {
            BitmapFactory.decodeStream(it, null, options)
        } ?: throw IOException("Could not decode the profile photo.")
        val orientation = runCatching {
            contentResolver.openInputStream(uri)?.use {
                ExifInterface(it).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
            }
        }.getOrNull()
        val transform = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> transform.setScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> transform.setRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> transform.setScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                transform.setRotate(90f)
                transform.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_90 -> transform.setRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                transform.setRotate(-90f)
                transform.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_270 -> transform.setRotate(-90f)
        }
        val scale = minOf(1f, AVATAR_SIDE.toFloat() / maxOf(bitmap.width, bitmap.height))
        transform.postScale(scale, scale)
        return Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, transform, true)
    }

    companion object {
        private const val PHOTO_REQUEST = 4211
        private const val AVATAR_SIDE = 512
    }
}
