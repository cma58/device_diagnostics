import 'package:flutter/material.dart';

import '../services/test_engine.dart';

/// Gedeelde layout voor een testscherm: voortgangsbalk, "Test X van 14: naam",
/// instructie, body en een footer (meestal een [PassFailBar]).
class TestScaffold extends StatelessWidget {
  final int stepIndex; // 0-based
  final String testName;
  final String? instruction;
  final Widget child;
  final Widget? footer;

  const TestScaffold({
    super.key,
    required this.stepIndex,
    required this.testName,
    this.instruction,
    required this.child,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final total = TestEngine.total;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (stepIndex + 1) / total,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE0E0E0),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Test ${stepIndex + 1} van $total',
                style: const TextStyle(
                  color: Color(0xFF757575),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                testName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (instruction != null) ...[
                const SizedBox(height: 6),
                Text(
                  instruction!,
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
              ],
              const SizedBox(height: 16),
              Expanded(child: child),
              if (footer != null) ...[
                const SizedBox(height: 12),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
