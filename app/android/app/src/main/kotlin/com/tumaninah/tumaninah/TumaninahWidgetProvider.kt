package com.tumaninah.tumaninah

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class TumaninahWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        const val PREFS_NAME = "tumaninah_widget_prefs"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, TumaninahWidgetProvider::class.java)
            )
            for (id in ids) {
                updateWidget(context, manager, id)
            }
        }

        private fun toArabicDigits(num: Int): String {
            val digits = charArrayOf('٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩')
            return num.toString().map { ch ->
                if (ch in '0'..'9') digits[ch - '0'] else ch
            }.joinToString("")
        }

        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val lastPage = prefs.getInt("lastPage", 1)
            val surahName = prefs.getString("surahName", "سورة الفاتحة") ?: "سورة الفاتحة"
            val todayAdhkar = prefs.getInt("todayAdhkar", 0)
            val dailyGoal = prefs.getInt("dailyGoal", 300)

            val views = RemoteViews(context.packageName, R.layout.tumaninah_widget)
            views.setTextViewText(R.id.widget_page_badge, "ص ${toArabicDigits(lastPage)}")
            views.setTextViewText(R.id.widget_surah, "أكمل القراءة: $surahName")
            views.setTextViewText(
                R.id.widget_adhkar_count,
                "${toArabicDigits(todayAdhkar)} / ${toArabicDigits(dailyGoal)} ذكر"
            )

            // Tap anywhere on widget to jump directly into the Mushaf tab!
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("open_tab", 1)
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                201,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            // Tap bottom Adhkar pill -> Open Adhkar tab directly!
            val adhkarIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("open_tab", 2)
            }
            val adhkarPending = PendingIntent.getActivity(
                context,
                202,
                adhkarIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_adhkar_pill, adhkarPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
