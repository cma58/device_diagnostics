import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/test_result.dart';
import '../../services/device_info_service.dart';
import '../../services/key_nav.dart';
import '../../widgets/pass_fail_bar.dart';
import '../../widgets/test_scaffold.dart';
import 'test_common.dart';

class ButtonsTestScreen extends StatefulWidget {
  final int stepIndex;
  final ResultCallback onResult;
  const ButtonsTestScreen({
    super.key,
    required this.stepIndex,
    required this.onResult,
  });

  @override
  State<ButtonsTestScreen> createState() => _ButtonsTestScreenState();
}

class _ButtonsTestScreenState extends State<ButtonsTestScreen> {
  Timer? _timer;
  bool _volUp = false;
  bool _volDown = false;
  bool _power = false; // handmatig — power kan niet worden onderschept

  @override
  void initState() {
    super.initState();
    // Deze test wil rúwe volumedrukken zien: pauzeer de knop-navigatie zodat
    // die de toetsen niet wegvangt of consumeert.
    KeyNav.instance.suspend();
    _timer = Timer.periodic(const Duration(milliseconds: 400), (_) => _poll());
  }

  Future<void> _poll() async {
    final keys = await DeviceInfoService.pollPressedButtons();
    if (keys.isEmpty || !mounted) return;
    setState(() {
      if (keys.contains('volume_up')) _volUp = true;
      if (keys.contains('volume_down')) _volDown = true;
    });
  }

  bool get _allDetected => _volUp && _volDown && _power;

  void _done(TestStatus status, String details) {
    widget.onResult(TestResult(
      testId: 'buttons',
      testName: 'Knoppen',
      status: status,
      details: details,
    ));
  }

  @override
  void dispose() {
    _timer?.cancel();
    // Knop-navigatie weer inschakelen voor de volgende schermen.
    KeyNav.instance.resume();
    super.dispose();
  }

  Widget _row(String label, bool ok, {VoidCallback? onTap}) {
    return Card(
      child: ListTile(
        leading: Icon(
          ok ? Icons.check_circle : Icons.radio_button_unchecked,
          color: ok ? const Color(0xFF2E7D32) : Colors.grey,
          size: 32,
        ),
        title: Text(label, style: const TextStyle(fontSize: 18)),
        trailing: onTap != null && !ok
            ? TextButton(onPressed: onTap, child: const Text('Werkt'))
            : null,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TestScaffold(
      stepIndex: widget.stepIndex,
      testName: 'Knoppen',
      instruction: 'Druk op volume omhoog en omlaag. Bevestig de aan/uit-knop.',
      footer: PassFailBar(
        passLabel: 'Alle knoppen OK',
        failLabel: 'Knop defect',
        enabled: true,
        onPass: () => _allDetected
            ? _done(TestStatus.pass, 'Volume ↑/↓ + aan/uit werken')
            : _done(
                TestStatus.warning,
                'Niet alle knoppen bevestigd (↑:$_volUp ↓:$_volDown ⏻:$_power)',
              ),
        onFail: () => _done(TestStatus.fail, 'Minstens één knop defect'),
        onSkip: () => _done(TestStatus.skipped, 'Overgeslagen'),
      ),
      child: Column(
        children: [
          _row('Volume omhoog', _volUp),
          _row('Volume omlaag', _volDown),
          _row('Aan/uit-knop', _power, onTap: () => setState(() => _power = true)),
          const SizedBox(height: 8),
          const Text(
            'Tip: de aan/uit-knop kan niet automatisch worden gedetecteerd — '
            'test hem fysiek en tik op "Werkt".',
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
