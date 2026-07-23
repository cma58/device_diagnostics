import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/diagnostic_report.dart';
import '../models/test_result.dart';
import '../services/test_engine.dart';
import '../state/session_providers.dart';
import '../theme.dart';

class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final customer = session.customer;
    if (customer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rapport')),
        body: Center(
          child: ElevatedButton(
            onPressed: () => context.go('/'),
            child: const Text('Geen sessie — terug naar inname'),
          ),
        ),
      );
    }

    // Resultaten in de vaste testvolgorde.
    final ordered = [
      for (final def in TestEngine.tests)
        session.resultFor(def.id) ??
            TestResult(
              testId: def.id,
              testName: def.name,
              status: TestStatus.pending,
            ),
    ];
    final report = DiagnosticReport(customer: customer, results: ordered);
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(customer.intakeDate);

    return Scaffold(
      appBar: AppBar(title: const Text('Diagnose Rapport')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${AppConfig.companyName} — Diagnose Rapport',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          Text('Datum: $dateStr', style: const TextStyle(color: Colors.black54)),
          Text('Medewerker: ${customer.employeeName}',
              style: const TextStyle(color: Colors.black54)),
          Text('Ref: ${report.referenceNumber}',
              style: const TextStyle(color: Colors.black45, fontSize: 12)),
          const SizedBox(height: 12),
          _sectionCard('Klantgegevens', [
            _kv('Naam', customer.name),
            _kv('Telefoon', customer.phone),
            _kv('Model', customer.deviceModel),
            _kv('IMEI', customer.imei),
            _kv('Klacht', customer.complaint),
          ]),
          const SizedBox(height: 8),
          _resultsCard(ordered),
          const SizedBox(height: 8),
          _summaryCard(report),
          const SizedBox(height: 16),
          SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              // Fase 2: handtekening + PDF nog niet gebouwd.
              onPressed: null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.green.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.draw),
              label: const Text(
                'Klant laat tekenen →  (Fase 2)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Handtekening & PDF komen in Fase 2.',
              style: TextStyle(color: Colors.black45, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              ref.read(sessionProvider.notifier).reset();
              context.go('/');
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Nieuwe diagnose'),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(String title, List<Widget> rows) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const Divider(),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(k, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _resultsCard(List<TestResult> results) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Testresultaten',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const Divider(),
            ...results.map((r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.status.emoji, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.testName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            if (r.details != null)
                              Text(r.details!,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                      ),
                      Text(
                        r.status.label,
                        style: TextStyle(
                          color: r.status.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(DiagnosticReport report) {
    return Card(
      color: const Color(0xFFF1F8E9),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Samenvatting',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('${report.passCount} / ${TestEngine.total} tests OK'),
            if (report.failCount > 0)
              Text('${report.failCount} DEFECT',
                  style: const TextStyle(color: AppColors.red)),
            if (report.warningCount > 0)
              Text('${report.warningCount} WAARSCHUWING',
                  style: const TextStyle(color: AppColors.orange)),
            if (report.skippedCount > 0)
              Text('${report.skippedCount} NVT',
                  style: const TextStyle(color: AppColors.grey)),
          ],
        ),
      ),
    );
  }
}
