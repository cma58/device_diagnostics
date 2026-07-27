import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';

/// Batterijdetails uit de native BatteryManager (temp/health/voltage die
/// battery_plus niet geeft).
class BatteryDetails {
  final int level; // %
  final double temperature; // °C
  final int voltage; // mV
  final String health; // GOOD, OVERHEAT, ...
  final String status; // CHARGING, DISCHARGING, FULL, ...
  final bool isCharging;

  const BatteryDetails({
    required this.level,
    required this.temperature,
    required this.voltage,
    required this.health,
    required this.status,
    required this.isCharging,
  });
}

/// Brug naar native Android (Kotlin) voor info die Flutter-plugins niet
/// betrouwbaar geven: IMEI, batterijdetails, Bluetooth-status, knop-events.
class DeviceInfoService {
  static const _channel = MethodChannel('quickscan/native');

  /// Auto-detect merk + model via device_info_plus. Werkt zonder permissies.
  static Future<String> detectModel() async {
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      final brand = info.manufacturer.isNotEmpty ? info.manufacturer : info.brand;
      return '${_capitalize(brand)} ${info.model}'.trim();
    } catch (_) {
      return '';
    }
  }

  /// Probeer de IMEI native uit te lezen. Op Android 10+ blokkeert het OS dit
  /// voor niet-systeem-apps → dan null (handmatig invullen).
  static Future<String?> detectImei() async {
    try {
      final imei = await _channel.invokeMethod<String>('getImei');
      if (imei == null || imei.isEmpty) return null;
      return imei;
    } catch (_) {
      return null;
    }
  }

  static Future<BatteryDetails?> batteryDetails() async {
    try {
      final map = await _channel.invokeMethod<Map>('getBatteryDetails');
      if (map == null) return null;
      return BatteryDetails(
        level: (map['level'] as num?)?.toInt() ?? -1,
        temperature: (map['temperature'] as num?)?.toDouble() ?? -1,
        voltage: (map['voltage'] as num?)?.toInt() ?? -1,
        health: (map['health'] as String?) ?? 'UNKNOWN',
        status: (map['status'] as String?) ?? 'UNKNOWN',
        isCharging: (map['isCharging'] as bool?) ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<bool> isBluetoothSupported() async {
    try {
      return await _channel.invokeMethod<bool>('isBluetoothSupported') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isBluetoothOn() async {
    try {
      return await _channel.invokeMethod<bool>('isBluetoothOn') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Vraagt native welke fysieke knoppen sinds de vorige oproep zijn ingedrukt
  /// (volume up/down). Reset de native buffer.
  static Future<List<String>> pollPressedButtons() async {
    try {
      final list = await _channel.invokeMethod<List>('getAndResetPressedKeys');
      return (list ?? const []).map((e) => e.toString()).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Zet knop-navigatie aan/uit in de native laag. Aan = volumeknoppen worden
  /// geconsumeerd (systeemvolume verandert niet) en sturen de UI-navigatie aan.
  static Future<void> setKeyNavMode(bool enabled) async {
    try {
      await _channel.invokeMethod('setKeyNavMode', {'enabled': enabled});
    } catch (_) {}
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
