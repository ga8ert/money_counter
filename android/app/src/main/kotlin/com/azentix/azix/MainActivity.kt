package com.azentix.azix

import android.content.ComponentName
import android.content.pm.PackageManager
import android.content.res.Configuration
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    /** 'light' / 'dark' from the app's settings; null = follow the phone. */
    private var iconTheme: String? = null
    private var iconThemeKnown = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "money_counter/app_icon")
            .setMethodCallHandler { call, result ->
                if (call.method == "setIcon") {
                    iconTheme = call.arguments as String?
                    iconThemeKnown = true
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    // Swapping the launcher entry while the app is on screen can close it on
    // some phones, so the icon is switched once the app is in the background.
    override fun onStop() {
        super.onStop()
        if (iconThemeKnown) applyIcon()
    }

    private fun applyIcon() {
        val dark = when (iconTheme) {
            "dark" -> true
            "light" -> false
            else -> (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
                Configuration.UI_MODE_NIGHT_YES
        }
        val pkg = MainActivity::class.java.`package`!!.name
        setAlias("$pkg.LightIcon", enabled = !dark, enabledByDefault = true)
        setAlias("$pkg.DarkIcon", enabled = dark, enabledByDefault = false)
    }

    private fun setAlias(className: String, enabled: Boolean, enabledByDefault: Boolean) {
        val component = ComponentName(this, className)
        val pm = packageManager
        val current = when (pm.getComponentEnabledSetting(component)) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> enabledByDefault
            else -> false
        }
        if (current == enabled) return
        pm.setComponentEnabledSetting(
            component,
            if (enabled) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP,
        )
    }
}
