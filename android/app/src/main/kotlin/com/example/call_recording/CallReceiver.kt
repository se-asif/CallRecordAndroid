package com.example.call_recording

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.database.Cursor
import android.provider.CallLog
import android.telephony.TelephonyManager
import android.util.Log

class CallReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "CallReceiver"
        private var lastState = TelephonyManager.CALL_STATE_IDLE
        private var isIncoming = false
        private var savedNumber: String? = null
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == "android.intent.action.PHONE_STATE") {
            val stateStr = intent.getStringExtra(TelephonyManager.EXTRA_STATE)
            val number = intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER)
            Log.d(TAG, "PHONE_STATE: $stateStr, Number from intent: $number")
            
            var state = 0
            if (stateStr == TelephonyManager.EXTRA_STATE_IDLE) {
                state = TelephonyManager.CALL_STATE_IDLE
            } else if (stateStr == TelephonyManager.EXTRA_STATE_OFFHOOK) {
                state = TelephonyManager.CALL_STATE_OFFHOOK
            } else if (stateStr == TelephonyManager.EXTRA_STATE_RINGING) {
                state = TelephonyManager.CALL_STATE_RINGING
            }

            onCallStateChanged(context, state, number)
        } else if (intent.action == Intent.ACTION_NEW_OUTGOING_CALL) {
            val number = intent.getStringExtra(Intent.EXTRA_PHONE_NUMBER)
            savedNumber = number
            Log.d(TAG, "New outgoing call to: $number")
        }
    }

    private fun onCallStateChanged(context: Context, state: Int, number: String?) {
        if (lastState == state) {
            return
        }

        var effectiveNumber = number ?: savedNumber

        // Fallback to CallLog if number is missing (Common on Android 10+)
        if (effectiveNumber == null || effectiveNumber.isEmpty() || effectiveNumber == "Unknown") {
            effectiveNumber = getLatestCallLogNumber(context)
            Log.d(TAG, "Retrieved number from CallLog fallback: $effectiveNumber")
        }

        when (state) {
            TelephonyManager.CALL_STATE_RINGING -> {
                isIncoming = true
                savedNumber = effectiveNumber
                sendCallUpdate(context, "RINGING", effectiveNumber)
            }
            TelephonyManager.CALL_STATE_OFFHOOK -> {
                if (lastState != TelephonyManager.CALL_STATE_RINGING) {
                    isIncoming = false
                    sendCallUpdate(context, "OFFHOOK_OUTGOING", effectiveNumber)
                } else {
                    sendCallUpdate(context, "OFFHOOK_INCOMING", effectiveNumber)
                }
            }
            TelephonyManager.CALL_STATE_IDLE -> {
                if (lastState == TelephonyManager.CALL_STATE_RINGING) {
                    sendCallUpdate(context, "MISSED", effectiveNumber)
                } else if (isIncoming) {
                    sendCallUpdate(context, "INCOMING_ENDED", effectiveNumber)
                } else {
                    sendCallUpdate(context, "OUTGOING_ENDED", effectiveNumber)
                }
                savedNumber = null // Reset for next session
            }
        }
        lastState = state
    }

    private fun getLatestCallLogNumber(context: Context): String? {
        try {
            val projection = arrayOf(CallLog.Calls.NUMBER)
            val sortOrder = "${CallLog.Calls.DATE} DESC"
            val cursor: Cursor? = context.contentResolver.query(
                CallLog.Calls.CONTENT_URI,
                projection,
                null,
                null,
                sortOrder
            )

            cursor?.use {
                if (it.moveToFirst()) {
                    return it.getString(0)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error querying CallLog: ${e.message}")
        }
        return null
    }

    private fun sendCallUpdate(context: Context, state: String, number: String?) {
        val intent = Intent("CALL_UPDATE")
        intent.putExtra("state", state)
        intent.putExtra("number", number ?: "Unknown")
        intent.putExtra("timestamp", System.currentTimeMillis())
        context.sendBroadcast(intent)
        Log.d(TAG, "Call update sent: $state for $number")
    }
}
