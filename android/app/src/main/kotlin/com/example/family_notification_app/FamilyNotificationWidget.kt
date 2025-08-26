package com.example.family_notification_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class FamilyNotificationWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        fun updateAppWidget(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int) {
            val views = RemoteViews(context.packageName, R.layout.family_notification_widget)

            // おはようボタンのクリックリスナー
            val morningIntent = Intent(context, WidgetActionReceiver::class.java).apply {
                action = "WIDGET_BUTTON_CLICK"
                putExtra("action_type", "morning")
                putExtra("requestCode", 1001)
            }
            val morningPendingIntent = PendingIntent.getBroadcast(
                context, 1001, morningIntent, 
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.morning_button, morningPendingIntent)

            // おやすみボタンのクリックリスナー
            val nightIntent = Intent(context, WidgetActionReceiver::class.java).apply {
                action = "WIDGET_BUTTON_CLICK"
                putExtra("action_type", "night")
                putExtra("requestCode", 1002)
            }
            val nightPendingIntent = PendingIntent.getBroadcast(
                context, 1002, nightIntent, 
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.night_button, nightPendingIntent)

            // 緊急ボタンのクリックリスナー
            val emergencyIntent = Intent(context, WidgetActionReceiver::class.java).apply {
                action = "WIDGET_BUTTON_CLICK"
                putExtra("action_type", "emergency")
                putExtra("requestCode", 1003)
            }
            val emergencyPendingIntent = PendingIntent.getBroadcast(
                context, 1003, emergencyIntent, 
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.emergency_button, emergencyPendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}