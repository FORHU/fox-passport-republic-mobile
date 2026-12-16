package com.forhu.foxpassport

import android.app.ActivityManager
import android.content.Context
import android.os.Environment
import android.os.StatFs
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Stripe's payment sheet needs the support fragment manager.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Reports the phone's memory and free storage so the app can refuse a
        // phone below its minimum requirements (mobile#585).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.forhu.foxpassport/device")
            .setMethodCallHandler { call, result ->
                if (call.method != "specs") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val memory = ActivityManager.MemoryInfo()
                (getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager).getMemoryInfo(memory)
                val storage = StatFs(Environment.getDataDirectory().path)
                result.success(
                    mapOf(
                        "totalRamMb" to (memory.totalMem / (1024 * 1024)).toInt(),
                        "freeStorageMb" to (storage.availableBytes / (1024 * 1024)).toInt(),
                    ),
                )
            }
    }
}
