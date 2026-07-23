import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_router.dart';
import 'theme.dart';

void main() {
  runApp(const ProviderScope(child: QuickScanApp()));
}

class QuickScanApp extends StatelessWidget {
  const QuickScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'QuickScan Diagnose',
      theme: buildQuickScanTheme(),
      routerConfig: appRouter,
    );
  }
}
