package com.markday.app

import android.app.WallpaperManager
import android.content.Intent
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "com.markday.app/wallpaper"
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setWallpaper" -> {
                        val filePath = call.argument<String>("filePath")
                        val target = call.argument<String>("target") ?: "lock"
                        if (filePath.isNullOrBlank()) {
                            result.error("INVALID_ARG", "filePath is required", null)
                            return@setMethodCallHandler
                        }
                        executor.execute {
                            try {
                                val file = File(filePath)
                                if (!file.exists()) {
                                    mainHandler.post {
                                        result.error("FILE_NOT_FOUND", "Wallpaper file not found: $filePath", null)
                                    }
                                    return@execute
                                }
                                val bitmap = BitmapFactory.decodeFile(file.absolutePath)
                                    ?: throw IllegalStateException("Failed to decode bitmap from $filePath")
                                val wm = WallpaperManager.getInstance(applicationContext)
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && !wm.isSetWallpaperAllowed) {
                                    bitmap.recycle()
                                    mainHandler.post {
                                        result.error("NOT_ALLOWED", "Setting wallpaper is restricted on this device.", null)
                                    }
                                    return@execute
                                }
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                    val flag = when (target) {
                                        "home" -> WallpaperManager.FLAG_SYSTEM
                                        "both" -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                                        else -> WallpaperManager.FLAG_LOCK
                                    }
                                    wm.setBitmap(bitmap, null, true, flag)
                                } else {
                                    wm.setBitmap(bitmap)
                                }
                                bitmap.recycle()
                                mainHandler.post { result.success(true) }
                            } catch (e: Exception) {
                                mainHandler.post {
                                    result.error("WALLPAPER_ERROR", e.message ?: "Unknown wallpaper error", null)
                                }
                            }
                        }
                    }

                    "openBatterySettings" -> {
                        try {
                            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = Uri.fromParts("package", packageName, null)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("INTENT_ERROR", e.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }
}
