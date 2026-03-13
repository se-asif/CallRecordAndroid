package com.example.call_recording

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.MediaRecorder
import android.os.Build
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MonitoringService : Service() {
    private val CHANNEL_ID = "MonitoringServiceChannel"
    private val TAG = "MonitoringService"
    private var mediaRecorder: MediaRecorder? = null
    private var isRecording = false
    private var currentRecordingPath: String? = null

    private val callUpdateReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == "CALL_UPDATE") {
                val state = intent.getStringExtra("state")
                val number = intent.getStringExtra("number")
                Log.d(TAG, "Call update received in service: $state for $number")

                when (state) {
                    "OFFHOOK_INCOMING", "OFFHOOK_OUTGOING" -> startRecording(number)
                    "INCOMING_ENDED", "OUTGOING_ENDED", "MISSED", "IDLE" -> stopRecording()
                }
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        val filter = IntentFilter("CALL_UPDATE")
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(callUpdateReceiver, filter, RECEIVER_EXPORTED)
        } else {
            registerReceiver(callUpdateReceiver, filter)
        }
    }

    override fun onDestroy() {
        stopRecording()
        unregisterReceiver(callUpdateReceiver)
        super.onDestroy()
    }

    private fun startRecording(number: String?) {
        if (isRecording) return

        try {
            val timestamp = SimpleDateFormat("yyyyMMdd_HHmmss", Locale.getDefault()).format(Date())
            val fileName = "CallRec_${number ?: "Unknown"}_$timestamp.m4a"
            val dir = File(getExternalFilesDir(null), "Recordings")
            if (!dir.exists()) dir.mkdirs()
            
            val outputFile = File(dir, fileName)
            currentRecordingPath = outputFile.absolutePath

            mediaRecorder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                MediaRecorder(this)
            } else {
                MediaRecorder()
            }

            mediaRecorder?.apply {
                setAudioSource(MediaRecorder.AudioSource.MIC)
                setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                setOutputFile(currentRecordingPath)
                prepare()
                start()
            }
            
            isRecording = true
            Log.d(TAG, "Recording started: $currentRecordingPath")
            
            // Notify Flutter about the recording path
            sendRecordingStartedBroadcast(currentRecordingPath)

        } catch (e: Exception) {
            Log.e(TAG, "Error starting recording: ${e.message}")
            isRecording = false
        }
    }

    private fun stopRecording() {
        if (!isRecording) return

        try {
            mediaRecorder?.apply {
                stop()
                release()
            }
            Log.d(TAG, "Recording stopped: $currentRecordingPath")
            
            // Send final update to broadcast so Flutter gets the path
            sendRecordingStoppedBroadcast(currentRecordingPath)
        } catch (e: Exception) {
            Log.e(TAG, "Error stopping recording: ${e.message}")
        } finally {
            mediaRecorder = null
            isRecording = false
            currentRecordingPath = null
        }
    }

    private fun sendRecordingStartedBroadcast(path: String?) {
        val intent = Intent("RECORDING_UPDATE")
        intent.putExtra("status", "STARTED")
        intent.putExtra("path", path)
        sendBroadcast(intent)
    }

    private fun sendRecordingStoppedBroadcast(path: String?) {
        val intent = Intent("RECORDING_UPDATE")
        intent.putExtra("status", "STOPPED")
        intent.putExtra("path", path)
        sendBroadcast(intent)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notificationIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0, notificationIntent,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
        )

        val notification: Notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Enterprise Monitor")
            .setContentText("Monitoring system is active")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setOngoing(true)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_PHONE_CALL or
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE or
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION
            } else {
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_PHONE_CALL or
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE or
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION
            }
            startForeground(1, notification, type)
        } else {
            startForeground(1, notification)
        }

        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val serviceChannel = NotificationChannel(
                CHANNEL_ID,
                "Monitoring Service Channel",
                NotificationManager.IMPORTANCE_LOW
            )
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(serviceChannel)
        }
    }
}
