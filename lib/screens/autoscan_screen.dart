import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vibration/vibration.dart';

import '../models/customer.dart';
import '../models/test_result.dart';
import '../services/device_info_service.dart';
import '../services/storage_service.dart';
import '../services/test_engine.dart';
import '../state/session_providers.dart';
import '../theme.dart';
import 'tests/auto_tests.dart';

/// Auto-scan: draait zonder enige interactie alle tests die geen touch nodig
/// hebben (batterij, sensoren, wifi, bluetooth, gps, opladen) en markeert de
/// interactieve tests als NVT. Voor toestellen met een kapot touchscreen.
class AutoScanScreen extends ConsumerStatefulWidget {
  const AutoScanScreen({super.key});

  @override
  ConsumerState<AutoScanScreen> createState() => _AutoScanScreenState();
}

class _AutoScanScreenState extends ConsumerState<AutoScanScreen> {
  String _current = 'Voorbereiden…';
  int _done = 0;

  // Tests die automatisch (zonder touch) kunnen draaien.
  static final Map<String, Future<TestResult> Function()> _autoRunners = {
    'sensors': AutoTests.sensors,
    'battery': AutoTests.battery,
    'wifi': AutoTests.wifi,
    'bluetooth': AutoTests.bluetooth,
    'gps': AutoTests.gps,
    'charging': AutoTests.charging,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final notifier = ref.read(sessionProvider.notifier);

    // Minimale klantgegevens (geen touch nodig).
    final model = await DeviceInfoService.detectModel();
    final imei = await DeviceInfoService.detectImei();
    final employees = await StorageService.employees();
    notifier.setCustomer(Customer(
      name: 'Auto-scan',
      phone: '',
      deviceModel: model.isNotEmpty ? model : 'Onbekend',
      imei: (imei != null && imei.isNotEmpty) ? imei : 'Onbekend',
      complaint: 'Automatische scan — touchscreen niet bruikbaar',
      intakeDate: DateTime.now(),
      employeeName: employees.isNotEmpty ? employees.first : 'Onbekend',
    ));

    for (final def in TestEngine.tests) {
      if (!mounted) return;
      setState(() => _current = def.name);

      final runner = _autoRunners[def.id];
      if (runner != null) {
        notifier.addResult(await runner());
      } else if (def.id == 'vibration') {
        await _fireVibration();
        notifier.addResult(TestResult(
          testId: 'vibration',
          testName: 'Vibratie',
          status: TestStatus.skipped,
          details: 'Trilling afgevuurd — bevestiging vereist (geen interactie)',
        ));
      } else {
        notifier.addResult(TestResult(
          testId: def.id,
          testName: def.name,
          status: TestStatus.skipped,
          details: 'Vereist interactie — overgeslagen in auto-scan',
        ));
      }
      if (!mounted) return;
      setState(() => _done++);
    }

    if (!mounted) return;
    context.go('/report');
  }

  Future<void> _fireVibration() async {
    try {
      if (await Vibration.hasVibrator() == true) {
        Vibration.vibrate(duration: 500);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final total = TestEngine.total;
    return Scaffold(
      appBar: AppBar(title: const Text('Auto-scan')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bolt, size: 72, color: AppColors.green),
              const SizedBox(height: 16),
              const Text(
                'Automatische diagnose bezig',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Geen bediening nodig — geschikt voor een kapot touchscreen.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black.withValues(alpha: 0.6)),
              ),
              const SizedBox(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: total == 0 ? null : _done / total,
                  minHeight: 10,
                  backgroundColor: const Color(0xFFE0E0E0),
                ),
              ),
              const SizedBox(height: 16),
              Text('$_current  ($_done/$total)'),
            ],
          ),
        ),
      ),
    );
  }
}
