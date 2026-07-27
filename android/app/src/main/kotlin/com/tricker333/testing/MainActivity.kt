package com.tricker333.testing

import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.telephony.TelephonyManager
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "quickscan/native"

    // Wachtrij van ingedrukte fysieke knoppen (knoppen-test + knop-navigatie).
    // Een geordende lijst zodat de navigatie de volgorde/herhaling behoudt; de
    // knoppen-test gebruikt gewoon `contains`.
    private val pressedKeys = ArrayList<String>()

    // Wanneer aan, sturen de volumeknoppen de UI-navigatie aan en wordt de toets
    // geconsumeerd (systeemvolume verandert niet). De knoppen-test zet dit uit.
    @Volatile private var navModeEnabled = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getImei" -> result.success(getImei())
                    "getBatteryDetails" -> result.success(getBatteryDetails())
                    "isBluetoothSupported" -> result.success(isBluetoothSupported())
                    "isBluetoothOn" -> result.success(isBluetoothOn())
                    "getAndResetPressedKeys" -> {
                        val keys = ArrayList(pressedKeys)
                        pressedKeys.clear()
                        result.success(keys)
                    }
                    "setKeyNavMode" -> {
                        navModeEnabled = call.argument<Boolean>("enabled") ?: false
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {
        when (keyCode) {
            KeyEvent.KEYCODE_VOLUME_UP -> {
                pressedKeys.add("volume_up")
                if (navModeEnabled) return true
            }
            KeyEvent.KEYCODE_VOLUME_DOWN -> {
                pressedKeys.add("volume_down")
                if (navModeEnabled) return true
            }
        }
        return super.onKeyDown(keyCode, event)
    }

    override fun onKeyUp(keyCode: Int, event: KeyEvent?): Boolean {
        if (navModeEnabled &&
            (keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN)
        ) {
            // Toets consumeren zodat het volumepaneel niet verschijnt.
            return true
        }
        return super.onKeyUp(keyCode, event)
    }

    private fun getImei(): String? {
        return try {
            val tm = getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
            @Suppress("DEPRECATION", "HardwareIds")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) tm.imei else tm.deviceId
        } catch (e: Exception) {
            // Android 10+ blokkeert IMEI voor niet-systeem-apps → handmatig invullen.
            null
        }
    }

    private fun getBatteryDetails(): Map<String, Any> {
        val intent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = intent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = intent?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
        val pct = if (level >= 0 && scale > 0) (level * 100 / scale) else -1
        val tempTenths = intent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1) ?: -1
        val voltage = intent?.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1) ?: -1
        val healthInt = intent?.getIntExtra(BatteryManager.EXTRA_HEALTH, -1) ?: -1
        val statusInt = intent?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1

        val isCharging = statusInt == BatteryManager.BATTERY_STATUS_CHARGING ||
            statusInt == BatteryManager.BATTERY_STATUS_FULL

        return mapOf(
            "level" to pct,
            "temperature" to if (tempTenths > 0) tempTenths / 10.0 else -1.0,
            "voltage" to voltage,
            "health" to healthToString(healthInt),
            "status" to statusToString(statusInt),
            "isCharging" to isCharging
        )
    }

    private fun healthToString(h: Int): String = when (h) {
        BatteryManager.BATTERY_HEALTH_GOOD -> "GOOD"
        BatteryManager.BATTERY_HEALTH_OVERHEAT -> "OVERHEAT"
        BatteryManager.BATTERY_HEALTH_DEAD -> "DEAD"
        BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE -> "OVER_VOLTAGE"
        BatteryManager.BATTERY_HEALTH_UNSPECIFIED_FAILURE -> "FAILURE"
        BatteryManager.BATTERY_HEALTH_COLD -> "COLD"
        else -> "UNKNOWN"
    }

    private fun statusToString(s: Int): String = when (s) {
        BatteryManager.BATTERY_STATUS_CHARGING -> "CHARGING"
        BatteryManager.BATTERY_STATUS_DISCHARGING -> "DISCHARGING"
        BatteryManager.BATTERY_STATUS_FULL -> "FULL"
        BatteryManager.BATTERY_STATUS_NOT_CHARGING -> "NOT_CHARGING"
        else -> "UNKNOWN"
    }

    private fun isBluetoothSupported(): Boolean {
        return try {
            val bm = getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
            bm?.adapter != null
        } catch (e: Exception) {
            false
        }
    }

    private fun isBluetoothOn(): Boolean {
        return try {
            val bm = getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
            bm?.adapter?.isEnabled ?: false
        } catch (e: Exception) {
            false
        }
    }
}
