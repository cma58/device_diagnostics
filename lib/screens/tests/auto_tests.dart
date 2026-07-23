import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../models/test_result.dart';
import '../../services/device_info_service.dart';

/// Verzameling van de automatische (plugin/native) test-runners.
class AutoTests {
  static Future<TestResult> battery() async {
    final details = await DeviceInfoService.batteryDetails();
    int level;
    if (details != null && details.level >= 0) {
      level = details.level;
    } else {
      level = await Battery().batteryLevel;
    }

    final temp = details?.temperature ?? -1;
    final health = details?.health ?? 'UNKNOWN';
    final voltage = details?.voltage ?? -1;

    final parts = <String>['Niveau: $level%'];
    if (temp > 0) parts.add('Temp: ${temp.toStringAsFixed(1)}°C');
    if (voltage > 0) parts.add('Spanning: ${voltage}mV');
    if (health != 'UNKNOWN') parts.add('Gezondheid: $health');

    TestStatus status = TestStatus.pass;
    if (temp > 45) {
      status = TestStatus.warning;
      parts.add('⚠️ Temperatuur hoog (>45°C)');
    } else if (health != 'GOOD' && health != 'UNKNOWN') {
      status = TestStatus.warning;
      parts.add('⚠️ Batterijgezondheid niet GOOD');
    }

    return TestResult(
      testId: 'battery',
      testName: 'Batterij',
      status: status,
      details: parts.join(' · '),
    );
  }

  static Future<TestResult> wifi() async {
    final results = await Connectivity().checkConnectivity();
    final onWifi = results.contains(ConnectivityResult.wifi);
    return TestResult(
      testId: 'wifi',
      testName: 'WiFi',
      status: onWifi ? TestStatus.pass : TestStatus.warning,
      details: onWifi
          ? 'Verbonden via WiFi'
          : 'Geen actieve WiFi-verbinding — controleer handmatig of WiFi aan staat',
    );
  }

  static Future<TestResult> bluetooth() async {
    final supported = await DeviceInfoService.isBluetoothSupported();
    if (!supported) {
      return TestResult(
        testId: 'bluetooth',
        testName: 'Bluetooth',
        status: TestStatus.fail,
        details: 'Geen Bluetooth-adapter gevonden',
      );
    }
    final on = await DeviceInfoService.isBluetoothOn();
    return TestResult(
      testId: 'bluetooth',
      testName: 'Bluetooth',
      status: on ? TestStatus.pass : TestStatus.warning,
      details: on ? 'Bluetooth staat aan' : 'Bluetooth staat uit — zet aan en test opnieuw',
    );
  }

  static Future<TestResult> gps() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return TestResult(
          testId: 'gps',
          testName: 'GPS',
          status: TestStatus.skipped,
          details: 'Locatieservice uit',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return TestResult(
          testId: 'gps',
          testName: 'GPS',
          status: TestStatus.skipped,
          details: 'Geen locatietoestemming',
        );
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return TestResult(
        testId: 'gps',
        testName: 'GPS',
        status: TestStatus.pass,
        details:
            'Fix gevonden · nauwkeurigheid ${pos.accuracy.toStringAsFixed(0)}m',
      );
    } on TimeoutException {
      return TestResult(
        testId: 'gps',
        testName: 'GPS',
        status: TestStatus.skipped,
        details: 'Geen fix binnen 15s (bv. binnen gebouw)',
      );
    } catch (e) {
      return TestResult(
        testId: 'gps',
        testName: 'GPS',
        status: TestStatus.skipped,
        details: 'Geen fix: $e',
      );
    }
  }

  static Future<TestResult> charging() async {
    final details = await DeviceInfoService.batteryDetails();
    bool charging;
    if (details != null) {
      charging = details.isCharging;
    } else {
      final state = await Battery().batteryState;
      charging =
          state == BatteryState.charging || state == BatteryState.full;
    }
    return TestResult(
      testId: 'charging',
      testName: 'Opladen',
      status: charging ? TestStatus.pass : TestStatus.warning,
      details: charging
          ? 'Stroom komt binnen (opladen)'
          : 'Geen lader gedetecteerd — sluit lader aan en test opnieuw',
    );
  }

  static Future<TestResult> sensors() async {
    final found = <String>[];
    Future<bool> sample<T>(Stream<T> stream) async {
      try {
        await stream.first.timeout(const Duration(seconds: 2));
        return true;
      } catch (_) {
        return false;
      }
    }

    if (await sample(accelerometerEventStream())) found.add('Accelerometer');
    if (await sample(gyroscopeEventStream())) found.add('Gyroscoop');
    if (await sample(magnetometerEventStream())) found.add('Magnetometer');

    final ok = found.length >= 2;
    return TestResult(
      testId: 'sensors',
      testName: 'Sensoren',
      status: ok ? TestStatus.pass : TestStatus.fail,
      details: found.isEmpty
          ? 'Geen sensordata ontvangen'
          : 'Data van: ${found.join(', ')}',
    );
  }
}
