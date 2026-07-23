import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/customer.dart';
import '../models/test_result.dart';

/// De lopende diagnose-sessie: klantgegevens + groeiende lijst testresultaten.
class DiagnosticSession {
  final Customer? customer;
  final List<TestResult> results;

  const DiagnosticSession({this.customer, this.results = const []});

  DiagnosticSession copyWith({
    Customer? customer,
    List<TestResult>? results,
  }) {
    return DiagnosticSession(
      customer: customer ?? this.customer,
      results: results ?? this.results,
    );
  }

  TestResult? resultFor(String testId) {
    for (final r in results) {
      if (r.testId == testId) return r;
    }
    return null;
  }
}

class DiagnosticSessionNotifier extends StateNotifier<DiagnosticSession> {
  DiagnosticSessionNotifier() : super(const DiagnosticSession());

  void setCustomer(Customer customer) {
    state = state.copyWith(customer: customer);
  }

  /// Voeg een resultaat toe of vervang het bestaande met dezelfde testId.
  void addResult(TestResult result) {
    final updated = [
      ...state.results.where((r) => r.testId != result.testId),
      result,
    ];
    state = state.copyWith(results: updated);
  }

  void reset() {
    state = const DiagnosticSession();
  }
}

final sessionProvider =
    StateNotifierProvider<DiagnosticSessionNotifier, DiagnosticSession>(
  (ref) => DiagnosticSessionNotifier(),
);
