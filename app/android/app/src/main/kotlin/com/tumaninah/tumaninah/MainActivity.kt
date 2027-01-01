package com.tumaninah.tumaninah

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val widgetChannel = "com.tumaninah/widget"
    private val updaterChannel = "com.tumaninah/updater"
    private var pendingTab: Int? = null
    private var widgetMethodChannel: MethodChannel? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleTabIntent(intent)
    }

    private fun handleTabIntent(intent: Intent?) {
        if (intent != null && intent.hasExtra("open_tab")) {
            val tab = intent.getIntExtra("open_tab", -1)
            if (tab in 0..3) {
                pendingTab = tab
                intent.removeExtra("open_tab")
                widgetMethodChannel?.invokeMethod("onOpenTab", tab)
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        handleTabIntent(intent)

        // 1. Native Home Screen Widget Channel (Mushaf + Interactive Tasbih)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannel)
        widgetMethodChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "updateWidget" -> {
                    val lastPage = call.argument<Int>("lastPage") ?: 1
                    val surahName = call.argument<String>("surahName") ?: "سورة الفاتحة"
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
                    TasbihWidgetProvider.updateAllWidgets(applicationContext)
                    result.success(true)
                }
                "consumePendingTab" -> {
                    val tab = pendingTab
                    pendingTab = null
                    result.success(tab)
                }
                "consumeWidgetTasbihDelta" -> {
                    val prefs = getSharedPreferences(
                        TumaninahWidgetProvider.PREFS_NAME,
                        Context.MODE_PRIVATE
                    )
                    val delta = prefs.getInt("widgetTasbihDelta", 0)
                    if (delta > 0) {
                        prefs.edit().putInt("widgetTasbihDelta", 0).apply()
                    }
                    result.success(delta)
                }
                "pinWidget" -> {
                    val type = call.argument<String>("type") ?: "mushaf"
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        val appWidgetManager = AppWidgetManager.getInstance(applicationContext)
                        if (appWidgetManager.isRequestPinAppWidgetSupported) {
                            val provider = if (type == "tasbih") {
                                ComponentName(applicationContext, TasbihWidgetProvider::class.java)
                            } else {
                                ComponentName(applicationContext, TumaninahWidgetProvider::class.java)
                            }
                            val callbackIntent = Intent(applicationContext, if (type == "tasbih") TasbihWidgetProvider::class.java else TumaninahWidgetProvider::class.java)
                            val successCallback = android.app.PendingIntent.getBroadcast(
                                applicationContext,
                                if (type == "tasbih") 302 else 301,
                                callbackIntent,
                                android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE
                            )
                            val pinned = appWidgetManager.requestPinAppWidget(provider, null, successCallback)
                            result.success(pinned)
                        } else {
                            result.success(false)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "openWidgetPermissions" -> {
                    // On Xiaomi MIUI, "Home screen shortcuts" must be enabled for pinning widgets!
                    try {
                        val miuiIntent = Intent("miui.intent.action.APP_PERM_EDITOR").apply {
                            setClassName(
                                "com.miui.securitycenter",
                                "com.miui.permcenter.permissions.PermissionsEditorActivity"
                            )
                            putExtra("extra_pkgname", packageName)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(miuiIntent)
                        result.success(true)
                    } catch (_: Exception) {
                        try {
                            val settingsIntent = Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = android.net.Uri.parse("package:$packageName")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(settingsIntent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }

        // 2. Native Android In-App APK Auto-Updater Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, updaterChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAppVersion" -> {
                        try {
                            val pInfo = packageManager.getPackageInfo(packageName, 0)
                            result.success(pInfo.versionName ?: "1.0.0")
                        } catch (e: Exception) {
                            result.success("1.0.0")
                        }
                    }
                    "getDeviceAbi" -> {
                        val abi = Build.SUPPORTED_ABIS.firstOrNull() ?: "universal"
                        result.success(abi)
                    }
                    "getUpdateCacheDir" -> {
                        result.success(cacheDir.absolutePath)
                    }
                    "installApk" -> {
                        val filePath = call.argument<String>("path")
                        if (filePath.isNullOrEmpty()) {
                            result.error("INVALID_PATH", "APK path is empty", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val apkFile = File(filePath)
                            val uri = FileProvider.getUriForFile(
                                applicationContext,
                                "$packageName.fileprovider",
                                apkFile
                            )
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(uri, "application/vnd.android.package-archive")
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("INSTALL_FAILED", e.message, null)
                        }
                    }
                    "shareText" -> {
                        val text = call.argument<String>("text") ?: ""
                        val subject = call.argument<String>("subject") ?: "طمأنينة"
                        val chooserTitle = call.argument<String>("chooserTitle") ?: subject
                        try {
                            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_SUBJECT, subject)
                                putExtra(Intent.EXTRA_TEXT, text)
                            }
                            val chooser = Intent.createChooser(sendIntent, chooserTitle).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(chooser)
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
