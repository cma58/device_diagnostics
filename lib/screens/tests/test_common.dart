import 'package:flutter/material.dart';

import '../../models/test_result.dart';
import '../../theme.dart';
import '../../widgets/test_scaffold.dart';

typedef ResultCallback = void Function(TestResult result);

/// Elk testscherm implementeert deze signatuur: het krijgt de stap-index en
/// roept [onResult] aan wanneer de test klaar is.
typedef TestBuilder = Widget Function(int stepIndex, ResultCallback onResult);

/// Generieke weergave voor automatische data-tests: toont ~2s een laad-animatie,
/// draait de [runner] en toont daarna het resultaat met een "Volgende"-knop.
class AutoTestView extends StatefulWidget {
  final int stepIndex;
  final String testName;
  final String instruction;
  final Future<TestResult> Function() runner;
  final ResultCallback onResult;

  const AutoTestView({
    super.key,
    required this.stepIndex,
    required this.testName,
    required this.instruction,
    required this.runner,
    required this.onResult,
  });

  @override
  State<AutoTestView> createState() => _AutoTestViewState();
}

class _AutoTestViewState extends State<AutoTestView> {
  TestResult? _result;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final results = await Future.wait([
      widget.runner(),
      Future.delayed(const Duration(seconds: 2)),
    ]);
    if (!mounted) return;
    setState(() => _result = results.first as TestResult);
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return TestScaffold(
      stepIndex: widget.stepIndex,
      testName: widget.testName,
      instruction: widget.instruction,
      footer: result == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () => widget.onResult(result),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Volgende',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
      child: result == null
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Bezig met uitlezen…'),
                ],
              ),
            )
          : ResultPanel(result: result),
    );
  }
}

/// Toont een resultaat groot met emoji, status en details.
class ResultPanel extends StatelessWidget {
  final TestResult result;
  const ResultPanel({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(result.status.emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 8),
            Text(
              result.status.label,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: result.status.color,
              ),
            ),
            if (result.details != null) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  result.details!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
