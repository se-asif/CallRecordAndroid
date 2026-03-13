package com.example.call_recording

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import android.telephony.TelephonyManager

class CallAccessibilityService : AccessibilityService() {

    companion object {
        private const val TAG = "CallAccessibility"
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        // We can monitor window changes or UI elements here if needed 
        // to detect specific dialer behaviors, but for now, we'll
        // primarily rely on the system broadcasts which are enhanced 
        // when the accessibility service is active.
        
        if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            val packageName = event.packageName?.toString()
            if (packageName != null && (packageName.contains("dialer") || packageName.contains("telecom"))) {
                Log.d(TAG, "Dialer window changed: $packageName")
            }
        }
    }

    override fun onInterrupt() {
        Log.w(TAG, "Accessibility Service Interrupted")
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.i(TAG, "Accessibility Service Connected")
    }
}
