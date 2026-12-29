package com.tumaninah.tumaninah

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.tumaninah/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "updateWidget") {
                    val lastPage = call.argument<Int>("lastPage") ?: 562
                    val surahName = call.argument<String>("surahName") ?: "سورة الملك"
                    val todayAdhkar = call.argument<Int>("todayAdhkar") ?: 0
                    val dailyGoal = call.argument<Int>("dailyGoal") ?: 300

                    val prefs = getSharedPreferences(
                        TumaninahWidgetProvider.PREFS_NAME,
                        Context.MODE_PRIVATE
                    )
                    prefs.edit()
                        .putInt("lastPage", lastPage)
                        .putString("surahName", surahName)
                        .putInt("todayAdhkar", todayAdhkar)
                        .putInt("dailyGoal", dailyGoal)
                        .apply()

                    TumaninahWidgetProvider.updateAllWidgets(applicationContext)
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }
}
