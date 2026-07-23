import 'dart:typed_data';

import 'customer.dart';
import 'test_result.dart';

/// Volledig diagnose-rapport: klant + alle testresultaten (+ handtekening in Fase 2).
class DiagnosticReport {
  final Customer customer;
  final List<TestResult> results;
  final Uint8List? signatureImage; // Fase 2
  final DateTime? signatureDate; // Fase 2

  const DiagnosticReport({
    required this.customer,
    required this.results,
    this.signatureImage,
    this.signatureDate,
  });

  int get passCount =>
      results.where((r) => r.status == TestStatus.pass).length;
  int get failCount =>
      results.where((r) => r.status == TestStatus.fail).length;
  int get warningCount =>
      results.where((r) => r.status == TestStatus.warning).length;
  int get skippedCount =>
      results.where((r) => r.status == TestStatus.skipped).length;

  int get completedCount =>
      results.where((r) => r.status != TestStatus.pending).length;

  /// Referentienummer voor het rapport, bv. REP-20260721-123456789012345
  String get referenceNumber {
    final d = customer.intakeDate;
    final ymd =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    return 'REP-$ymd-${customer.imei}';
  }
}
