package com.abdulaki.abbabiyo

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.Calendar
import java.util.Locale

/**
 * Home screen widget: today's weather and the first alert for the active farm.
 *
 * The app saves already-localized text (keys and values are defined in
 * lib/features/weather_widget/models/weather_widget_data.dart; keep both in sync).
 * This class lays the text out and, when the forecast gets old, wakes the
 * Dart background refresh (weather_widget_background.dart) through home_widget.
 * Android calls [onUpdate] every 2 hours while a widget is on the home screen
 * (res/xml/farm_weather_widget_info.xml).
 */
class FarmWeatherWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val now = System.currentTimeMillis()
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, buildViews(context, widgetData, now))
        }
        if (appWidgetIds.isNotEmpty()) requestRefreshIfOld(context, widgetData, now)
    }

    private fun buildViews(context: Context, data: SharedPreferences, now: Long): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.farm_weather_widget)
        views.setOnClickPendingIntent(
            R.id.widget_root,
            HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse(OPEN_WEATHER_URI),
            ),
        )

        val hasFarm = data.getString(KEY_STATUS, null) == STATUS_OK
        val updatedAt = updatedAt(data)
        val showWeather = hasFarm && isCurrent(updatedAt, now)

        views.setTextViewText(
            R.id.widget_location,
            if (hasFarm) data.getString(KEY_LOCATION, null) ?: APP_NAME else APP_NAME,
        )
        if (hasFarm) {
            views.setViewVisibility(R.id.widget_refresh, View.VISIBLE)
            views.setOnClickPendingIntent(R.id.widget_refresh, refreshIntent(context))
        } else {
            views.setViewVisibility(R.id.widget_refresh, View.GONE)
        }

        if (showWeather) {
            views.setViewVisibility(R.id.widget_weather, View.VISIBLE)
            views.setViewVisibility(R.id.widget_message, View.GONE)
            views.setTextViewText(R.id.widget_icon, data.getString(KEY_ICON, ""))
            views.setTextViewText(R.id.widget_temperature, data.getString(KEY_TEMPERATURE, ""))
            views.setTextViewText(R.id.widget_condition, data.getString(KEY_CONDITION, ""))
            views.setTextViewText(R.id.widget_details, data.getString(KEY_DETAILS, ""))

            val alertTitle = data.getString(KEY_ALERT_TITLE, null)
            if (alertTitle == null) {
                views.setViewVisibility(R.id.widget_alert, View.GONE)
            } else {
                views.setViewVisibility(R.id.widget_alert, View.VISIBLE)
                views.setTextViewText(R.id.widget_alert_title, alertTitle)
                views.setTextViewText(R.id.widget_alert_body, data.getString(KEY_ALERT_BODY, ""))
            }

            val template = data.getString(KEY_UPDATED_TEMPLATE, null) ?: "{time}"
            views.setViewVisibility(R.id.widget_updated, View.VISIBLE)
            views.setTextViewText(R.id.widget_updated, template.replace("{time}", clockTime(updatedAt)))
        } else {
            views.setViewVisibility(R.id.widget_weather, View.GONE)
            views.setViewVisibility(R.id.widget_alert, View.GONE)
            views.setViewVisibility(R.id.widget_updated, View.GONE)
            views.setViewVisibility(R.id.widget_message, View.VISIBLE)
            // An old forecast is never shown as today's weather.
            val message = if (hasFarm) {
                data.getString(KEY_STALE_MESSAGE, null)
            } else {
                data.getString(KEY_MESSAGE, null)
            }
            views.setTextViewText(
                R.id.widget_message,
                message ?: context.getString(R.string.farm_weather_widget_open_app),
            )
        }
        return views
    }

    /** Wakes the Dart refresh when the forecast is old (at most every 20 minutes). */
    private fun requestRefreshIfOld(context: Context, data: SharedPreferences, now: Long) {
        if (data.getString(KEY_STATUS, null) != STATUS_OK) return
        if (now - updatedAt(data) < REFRESH_AFTER_MS) return
        val lastRequest = (data.all[KEY_REFRESH_REQUESTED_AT] as? Number)?.toLong() ?: 0L
        if (now - lastRequest in 0 until MIN_REQUEST_INTERVAL_MS) return
        data.edit().putLong(KEY_REFRESH_REQUESTED_AT, now).apply()
        try {
            refreshIntent(context).send()
        } catch (_: PendingIntent.CanceledException) {
            // Retried at the next update.
        }
    }

    private fun refreshIntent(context: Context): PendingIntent =
        HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse(REFRESH_URI))

    private fun updatedAt(data: SharedPreferences): Long =
        (data.all[KEY_UPDATED_AT] as? Number)?.toLong() ?: 0L

    /** Fresh enough to show as today's weather: under 6 hours old and from today. */
    private fun isCurrent(updatedAt: Long, now: Long): Boolean {
        if (now - updatedAt !in 0 until MAX_AGE_MS) return false
        val updated = Calendar.getInstance().apply { timeInMillis = updatedAt }
        val today = Calendar.getInstance().apply { timeInMillis = now }
        return updated.get(Calendar.YEAR) == today.get(Calendar.YEAR) &&
            updated.get(Calendar.DAY_OF_YEAR) == today.get(Calendar.DAY_OF_YEAR)
    }

    /** 24-hour time, like the app's formatters. */
    private fun clockTime(millis: Long): String {
        val time = Calendar.getInstance().apply { timeInMillis = millis }
        return String.format(
            Locale.US,
            "%02d:%02d",
            time.get(Calendar.HOUR_OF_DAY),
            time.get(Calendar.MINUTE),
        )
    }

    private companion object {
        const val APP_NAME = "Abbabiyo"
        const val OPEN_WEATHER_URI = "abbabiyo://weather"
        const val REFRESH_URI = "abbabiyo://widget/refresh"
        const val STATUS_OK = "ok"

        const val MAX_AGE_MS = 6 * 60 * 60 * 1000L
        const val REFRESH_AFTER_MS = 90 * 60 * 1000L
        const val MIN_REQUEST_INTERVAL_MS = 20 * 60 * 1000L

        const val KEY_STATUS = "farmWeather.status"
        const val KEY_MESSAGE = "farmWeather.message"
        const val KEY_STALE_MESSAGE = "farmWeather.staleMessage"
        const val KEY_UPDATED_TEMPLATE = "farmWeather.updatedTemplate"
        const val KEY_UPDATED_AT = "farmWeather.updatedAt"
        const val KEY_LOCATION = "farmWeather.location"
        const val KEY_ICON = "farmWeather.icon"
        const val KEY_TEMPERATURE = "farmWeather.temperature"
        const val KEY_CONDITION = "farmWeather.condition"
        const val KEY_DETAILS = "farmWeather.details"
        const val KEY_ALERT_TITLE = "farmWeather.alertTitle"
        const val KEY_ALERT_BODY = "farmWeather.alertBody"

        /** Written here only. */
        const val KEY_REFRESH_REQUESTED_AT = "farmWeather.refreshRequestedAt"
    }
}
