package com.example.call_recording

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.provider.Settings
import android.text.TextUtils
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.call_recording/monitor"
    private var methodChannel: MethodChannel? = null

    private val callUpdateReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            android.util.Log.d("MainActivity", "Broadcast received: ${intent?.action}")
            when (intent?.action) {
                "CALL_UPDATE" -> {
                    val state = intent.getStringExtra("state")
                    val number = intent.getStringExtra("number")
                    val timestamp = intent.getLongExtra("timestamp", System.currentTimeMillis())
                    
                    val data = mapOf(
                        "state" to state,
                        "number" to number,
                        "timestamp" to timestamp
                    )
                    runOnUiThread {
                        methodChannel?.invokeMethod("onCallUpdate", data)
                    }
                }
                "RECORDING_UPDATE" -> {
                    val status = intent.getStringExtra("status")
                    val path = intent.getStringExtra("path")
                    
                    val data = mapOf(
                        "status" to status,
                        "path" to path
                    )
                    runOnUiThread {
                        methodChannel?.invokeMethod("onRecordingUpdate", data)
                    }
                }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "startMonitoringService" -> {
                    val serviceIntent = Intent(this, MonitoringService::class.java)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(serviceIntent)
                    } else {
                        startService(serviceIntent)
                    }
                    result.success(true)
                }
                "stopMonitoringService" -> {
                    val serviceIntent = Intent(this, MonitoringService::class.java)
                    stopService(serviceIntent)
                    result.success(true)
                }
                "checkAccessibilityService" -> {
                    result.success(isAccessibilityServiceEnabled())
                }
                "openAccessibilitySettings" -> {
                    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    startActivity(intent)
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onStart() {
        super.onStart()
        val filter = IntentFilter()
        filter.addAction("CALL_UPDATE")
        filter.addAction("RECORDING_UPDATE")
        
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(callUpdateReceiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            registerReceiver(callUpdateReceiver, filter)
        }
    }

    override fun onStop() {
        super.onStop()
        // No longer unregistering receiver here to allow background monitoring
        // CallMonitorService will handle starts/stops via MethodChannel
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val expectedServiceName = ComponentName(this, CallAccessibilityService::class.java).flattenToString()
        val enabledServices = Settings.Secure.getString(contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES) ?: return false
        val colonSplitter = TextUtils.SimpleStringSplitter(':')
        colonSplitter.setString(enabledServices)
        while (colonSplitter.hasNext()) {
            val componentName = colonSplitter.next()
            if (componentName.equals(expectedServiceName, ignoreCase = true)) {
                return true
            }
        }
        return false
    }
}
