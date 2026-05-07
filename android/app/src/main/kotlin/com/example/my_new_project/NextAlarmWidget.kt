package com.example.my_new_project

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class NextAlarmWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.next_alarm_widget).apply {
                setTextViewText(
                    R.id.next_alarm_title,
                    widgetData.getString("next_alarm_title", "No alarm")
                )
                setTextViewText(
                    R.id.next_alarm_time,
                    widgetData.getString("next_alarm_time", "--:--")
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
