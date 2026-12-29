package com.tumaninah.tumaninah

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews

class TasbihWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        updateWidget(context, appWidgetManager, appWidgetId)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val prefs = context.getSharedPreferences(TumaninahWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
        when (intent.action) {
            ACTION_INCREMENT -> {
                var idx = prefs.getInt("tasbihIdx", 0)
                var count = prefs.getInt("tasbihCount", 0) + 1
                val todayTotal = prefs.getInt("todayAdhkar", 0) + 1
                val pendingDelta = prefs.getInt("widgetTasbihDelta", 0) + 1

                // Auto-advance to next Dhikr after 33!
                if (count >= 33) {
                    count = 0
                    idx = (idx + 1) % PHRASES.size
                }

                prefs.edit()
                    .putInt("tasbihIdx", idx)
                    .putInt("tasbihCount", count)
                    .putInt("todayAdhkar", todayTotal)
                    .putInt("widgetTasbihDelta", pendingDelta)
                    .apply()

                updateAllWidgets(context)
                TumaninahWidgetProvider.updateAllWidgets(context)
            }
            ACTION_NEXT_DHIKR -> {
                val nextIdx = (prefs.getInt("tasbihIdx", 0) + 1) % PHRASES.size
                prefs.edit()
                    .putInt("tasbihIdx", nextIdx)
                    .putInt("tasbihCount", 0)
                    .apply()
                updateAllWidgets(context)
            }
            ACTION_RESET -> {
                prefs.edit()
                    .putInt("tasbihCount", 0)
                    .apply()
                updateAllWidgets(context)
            }
            ACTION_SELECT_INDEX -> {
                val targetIdx = intent.getIntExtra("idx", 0).coerceIn(0, PHRASES.lastIndex)
                prefs.edit()
                    .putInt("tasbihIdx", targetIdx)
                    .putInt("tasbihCount", 0)
                    .apply()
                updateAllWidgets(context)
            }
        }
    }

    companion object {
        const val ACTION_INCREMENT = "com.tumaninah.tumaninah.ACTION_TASBIH_INCREMENT"
        const val ACTION_NEXT_DHIKR = "com.tumaninah.tumaninah.ACTION_TASBIH_NEXT"
        const val ACTION_RESET = "com.tumaninah.tumaninah.ACTION_TASBIH_RESET"
        const val ACTION_SELECT_INDEX = "com.tumaninah.tumaninah.ACTION_TASBIH_SELECT"

        private val PHRASES = arrayOf(
            "سبحان الله",
            "الحمد لله",
            "الله أكبر",
            "لا إله إلا الله",
            "أستغفر الله العظيم",
            "اللهم صلِّ على محمد"
        )

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, TasbihWidgetProvider::class.java)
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
            val prefs = context.getSharedPreferences(TumaninahWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
            val idx = prefs.getInt("tasbihIdx", 0).coerceIn(0, PHRASES.lastIndex)
            val count = prefs.getInt("tasbihCount", 0)
            val todayTotal = prefs.getInt("todayAdhkar", 0)

            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
            val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 110)
            val isCompactWidth = minWidth in 1..225
            val isCompactHeight = minHeight in 1..115

            val views = RemoteViews(context.packageName, R.layout.tasbih_widget)
            views.setTextViewText(R.id.tasbih_phrase, PHRASES[idx])
            views.setTextViewText(R.id.tasbih_counter_badge, toArabicDigits(count))
            views.setTextViewText(
                R.id.tasbih_step_label,
                if (isCompactWidth)
                    "${toArabicDigits(count)} / ٣٣ • اليوم: ${toArabicDigits(todayTotal)}"
                else
                    "${toArabicDigits(count)} من ٣٣ • ينتقل تلقائياً"
            )
            views.setProgressBar(R.id.tasbih_progress, 33, count.coerceIn(0, 33), false)
            views.setTextViewText(
                R.id.tasbih_today_total,
                "اليوم: ${toArabicDigits(todayTotal)}"
            )

            // Responsive adaptation for 3x2 / smaller resized widgets:
            views.setViewVisibility(R.id.tasbih_bottom_bar, if (isCompactHeight) View.GONE else View.VISIBLE)
            views.setViewVisibility(R.id.tasbih_today_total, if (isCompactWidth) View.GONE else View.VISIBLE)
            views.setViewVisibility(R.id.tasbih_reset_btn, if (minWidth in 1..190) View.GONE else View.VISIBLE)

            // Tap center area -> Increment Tasbih directly on Home Screen!
            val incIntent = Intent(context, TasbihWidgetProvider::class.java).apply {
                action = ACTION_INCREMENT
            }
            val incPending = PendingIntent.getBroadcast(
                context,
                101,
                incIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.tasbih_tap_area, incPending)

            // Tap "التالي" -> Cycle to next Dhikr
            val nextIntent = Intent(context, TasbihWidgetProvider::class.java).apply {
                action = ACTION_NEXT_DHIKR
            }
            val nextPending = PendingIntent.getBroadcast(
                context,
                102,
                nextIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.tasbih_next_btn, nextPending)

            // Tap "تصفير" -> Reset current counter
            val resetIntent = Intent(context, TasbihWidgetProvider::class.java).apply {
                action = ACTION_RESET
            }
            val resetPending = PendingIntent.getBroadcast(
                context,
                104,
                resetIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.tasbih_reset_btn, resetPending)

            // Bottom Quick-Switch Pills (SubhanAllah / Alhamdulillah / Allahu Akbar)
            val quickButtons = listOf(
                Pair(R.id.tasbih_quick_1, 0),
                Pair(R.id.tasbih_quick_2, 1),
                Pair(R.id.tasbih_quick_3, 2)
            )
            for ((viewId, phraseIdx) in quickButtons) {
                val selIntent = Intent(context, TasbihWidgetProvider::class.java).apply {
                    action = ACTION_SELECT_INDEX
                    putExtra("idx", phraseIdx)
                }
                val selPending = PendingIntent.getBroadcast(
                    context,
                    110 + phraseIdx,
                    selIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(viewId, selPending)
            }

            // Tap title -> Open Adhkar tab directly inside the app!
            val openAppIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("open_tab", 2)
            }
            val openAppPending = PendingIntent.getActivity(
                context,
                103,
                openAppIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.tasbih_open_app, openAppPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
