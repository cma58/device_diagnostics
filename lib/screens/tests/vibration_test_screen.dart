import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

import '../../models/test_result.dart';
import '../../widgets/pass_fail_bar.dart';
import '../../widgets/test_scaffold.dart';
import 'test_common.dart';

class VibrationTestScreen extends StatefulWidget {
  final int stepIndex;
  final ResultCallback onResult;
  const VibrationTestScreen({
    super.key,
    required this.stepIndex,
    required this.onResult,
  });

  @override
  State<VibrationTestScreen> createState() => _VibrationTestScreenState();
}

class _VibrationTestScreenState extends State<VibrationTestScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _vibrate());
  }

  Future<void> _vibrate() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        Vibration.vibrate(duration: 500);
      }
    } catch (_) {}
  }

  void _done(TestStatus status, String details) {
    widget.onResult(TestResult(
      testId: 'vibration',
      testName: 'Vibratie',
      status: status,
      details: details,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return TestScaffold(
      stepIndex: widget.stepIndex,
      testName: 'Vibratie',
      instruction: 'Het toestel trilt 500ms. Voel je de trilling?',
      footer: PassFailBar(
        passLabel: 'Gevoeld',
        failLabel: 'Niet gevoeld',
        onPass: () => _done(TestStatus.pass, 'Trilling gevoeld'),
        onFail: () => _done(TestStatus.fail, 'Geen trilling gevoeld'),
        onSkip: () => _done(TestStatus.skipped, 'Overgeslagen'),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.vibration, size: 96, color: Color(0xFF2E7D32)),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _vibrate,
              icon: const Icon(Icons.replay),
              label: const Text('Tril opnieuw'),
            ),
          ],
        ),
      ),
    );
  }
}
