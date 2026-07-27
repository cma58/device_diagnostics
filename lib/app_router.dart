import 'package:go_router/go_router.dart';

import 'screens/autoscan_screen.dart';
import 'screens/intake_screen.dart';
import 'screens/report_screen.dart';
import 'screens/test_menu_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const IntakeScreen(),
    ),
    GoRoute(
      path: '/tests',
      builder: (context, state) => const TestRunnerScreen(),
    ),
    GoRoute(
      path: '/autoscan',
      builder: (context, state) => const AutoScanScreen(),
    ),
    GoRoute(
      path: '/report',
      builder: (context, state) => const ReportScreen(),
    ),
  ],
);
