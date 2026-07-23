import 'package:flutter/material.dart';

enum TestStatus { pass, fail, skipped, warning, pending }

extension TestStatusX on TestStatus {
  String get label {
    switch (this) {
      case TestStatus.pass:
        return 'OK';
      case TestStatus.fail:
        return 'DEFECT';
      case TestStatus.warning:
        return 'WAARSCHUWING';
      case TestStatus.skipped:
        return 'NVT';
      case TestStatus.pending:
        return '—';
    }
  }

  String get emoji {
    switch (this) {
      case TestStatus.pass:
        return '✅';
      case TestStatus.fail:
        return '🔴';
      case TestStatus.warning:
        return '⚠️';
      case TestStatus.skipped:
        return '⏭️';
      case TestStatus.pending:
        return '⏳';
    }
  }

  Color get color {
    switch (this) {
      case TestStatus.pass:
        return const Color(0xFF2E7D32);
      case TestStatus.fail:
        return const Color(0xFFC62828);
      case TestStatus.warning:
        return const Color(0xFFEF6C00);
      case TestStatus.skipped:
        return const Color(0xFF757575);
      case TestStatus.pending:
        return const Color(0xFF9E9E9E);
    }
  }
}

/// Resultaat van één hardware-test.
class TestResult {
  final String testId;
  final String testName;
  final TestStatus status;
  final String? details;
  final DateTime timestamp;

  TestResult({
    required this.testId,
    required this.testName,
    required this.status,
    this.details,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
