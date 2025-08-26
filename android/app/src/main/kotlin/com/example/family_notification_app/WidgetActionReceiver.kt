package com.example.family_notification_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import androidx.core.app.NotificationCompat
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import org.json.JSONObject

class WidgetActionReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == "WIDGET_BUTTON_CLICK") {
            val actionType = intent.getStringExtra("action_type")
            
            when (actionType) {
                "morning" -> {
                    val message = "☀️ おはようございます！"
                    sendDiscordMessage(context, message, intent)
                    showLocalNotification(context, "おはよう", message)
                }
                "night" -> {
                    val message = "🌙 おやすみなさい"
                    sendDiscordMessage(context, message, intent)
                    showLocalNotification(context, "おやすみ", message)
                }
                "emergency" -> {
                    val message = "🚨 緊急事態が発生しました！"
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

                val fullMessage = "$senderName $message"

                val jsonPayload = JSONObject().apply {
                    put("content", fullMessage)
                    put("username", "家族通知アプリ")
                }

                OutputStreamWriter(connection.outputStream).use {
                    it.write(jsonPayload.toString())
                }
                connection.responseCode
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }

    private fun showLocalNotification(context: Context, title: String, message: String) {
        val channelId = "family_notification_channel"
        val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = notificationManager.getNotificationChannel(channelId)
            if (channel == null) {
                val newChannel = NotificationChannel(channelId, "家族通知", NotificationManager.IMPORTANCE_DEFAULT)
                notificationManager.createNotificationChannel(newChannel)
            }
        }

        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText("送信しました")
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)

        notificationManager.notify(System.currentTimeMillis().toInt(), builder.build())
    }
}