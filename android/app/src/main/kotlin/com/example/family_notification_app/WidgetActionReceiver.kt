package com.example.family_notification_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.media.MediaPlayer
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.NotificationCompat
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import org.json.JSONObject
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL

class WidgetActionReceiver : BroadcastReceiver() {
    private var mediaPlayer: MediaPlayer? = null

    // 音声を再生する関数
    private fun playSound(context: Context, soundResId: Int) {
        mediaPlayer?.release()
        
        try {
            mediaPlayer = MediaPlayer.create(context, soundResId)
            mediaPlayer?.start()
            
            mediaPlayer?.setOnCompletionListener {
                it.release()
                mediaPlayer = null
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    // 音声プレイヤーを解放する関数
    private fun releaseMediaPlayer() {
        mediaPlayer?.release()
        mediaPlayer = null
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == "WIDGET_BUTTON_CLICK") {
            val actionType = intent.getStringExtra("action_type")
            
            when (actionType) {
                "morning" -> {
                    val message = "☀️ おはようございます！"
                    playSound(context, R.raw.morning_sound)
                    sendDiscordMessage(context, message, intent)
                    showLocalNotification(context, "おはよう", message)
                }
                "night" -> {
                    val message = "🌙 おやすみなさい"
                    playSound(context, R.raw.night_sound)
                    sendDiscordMessage(context, message, intent)
                    showLocalNotification(context, "おやすみ", message)
                }
                "emergency" -> {
                    val message = "🚨 緊急事態が発生しました！"
                    playSound(context, R.raw.emergency_sound)
                    sendDiscordMessage(context, message, intent)
                    showLocalNotification(context, "緊急", message)
                }
            }
        }
    }

    private fun sendDiscordMessage(context: Context, message: String, intent: Intent) {
        val sharedPreferences: SharedPreferences = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val webhookUrl = sharedPreferences.getString("flutter.webhook_url", null)
        val senderName = intent.getStringExtra("sender_name") ?: sharedPreferences.getString("flutter.sender_name", "母")

        if (webhookUrl.isNullOrEmpty()) {
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            try {
                val url = URL(webhookUrl)
                val connection = url.openConnection() as HttpURLConnection
                connection.requestMethod = "POST"
                connection.setRequestProperty("Content-Type", "application/json")
                connection.doOutput = true

                val jsonBody = JSONObject()
                jsonBody.put("content", "${senderName}: $message")

                val outputStream = connection.outputStream
                val writer = OutputStreamWriter(outputStream, "UTF-8")
                writer.write(jsonBody.toString())
                writer.flush()
                writer.close()
                outputStream.close()

                connection.connect()
                connection.responseCode
                connection.disconnect()
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }

    private fun showLocalNotification(context: Context, title: String, message: String) {
        val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        
        // 通知チャンネルの作成（Android 8.0以上）
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "family_notification_channel",
                "家族通知",
                NotificationManager.IMPORTANCE_DEFAULT
            )
            notificationManager.createNotificationChannel(channel)
        }

        // 通知をタップしたときにアプリを開くインテント
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        // 通知の作成
        val notification = NotificationCompat.Builder(context, "family_notification_channel")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(message)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)
            .build()

        // 通知を表示
        notificationManager.notify(1, notification)
    }
}