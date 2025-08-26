package com.example.family_notification_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.family_notification_app/notification"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "sendPushNotification" -> {
                    val title = call.argument<String>("title") ?: ""
                    val body = call.argument<String>("body") ?: ""
                    val targetToken = call.argument<String>("targetToken") ?: ""
                    
                    // FlutterのNotificationServiceを呼び出すためのイベントを送信
                    sendNotificationEvent(title, body, targetToken)
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun sendNotificationEvent(title: String, body: String, targetToken: String) {
        // SharedPreferencesに通知データを保存してFlutterアプリに通知
        val sharedPreferences = getSharedPreferences("widget_notifications", MODE_PRIVATE)
        val editor = sharedPreferences.edit()
        editor.putString("pending_title", title)
        editor.putString("pending_body", body)
        editor.putString("pending_token", targetToken)
        editor.putBoolean("has_pending", true)
        editor.apply()
    }
}
