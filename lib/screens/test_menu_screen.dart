import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/test_result.dart';
import '../services/test_engine.dart';
import '../state/session_providers.dart';
import 'tests/auto_tests.dart';
import 'tests/buttons_test_screen.dart';
import 'tests/camera_test_screen.dart';
import 'tests/display_test_screen.dart';
import 'tests/microphone_test_screen.dart';
import 'tests/speaker_test_screen.dart';
import 'tests/test_common.dart';
import 'tests/touch_test_screen.dart';
import 'tests/vibration_test_screen.dart';
import 'package:camera/camera.dart';

/// Runner die de 14 tests op volgorde afwerkt. Elk testscherm levert een
/// [TestResult] terug; dat wordt in de sessie opgeslagen en de runner gaat door.
class TestRunnerScreen extends ConsumerStatefulWidget {
  const TestRunnerScreen({super.key});

  @override
  ConsumerState<TestRunnerScreen> createState() => _TestRunnerScreenState();
}

class _TestRunnerScreenState extends ConsumerState<TestRunnerScreen> {
  int _index = 0;

  void _onResult(TestResult result) {
    ref.read(sessionProvider.notifier).addResult(result);
    if (_index >= TestEngine.total - 1) {
      context.go('/report');
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final def = TestEngine.tests[_index];
    // Key op de test-id zodat elk testscherm zijn eigen state (her)opbouwt.
    final key = ValueKey('test_${def.id}');

    switch (def.id) {
      case 'touch':
        return TouchTestScreen(key: key, stepIndex: _index, onResult: _onResult);
      case 'display':
        return DisplayTestScreen(key: key, stepIndex: _index, onResult: _onResult);
      case 'camera_front':
        return CameraTestScreen(
          key: key,
          stepIndex: _index,
          onResult: _onResult,
          testId: 'camera_front',
          testName: 'Camera voor',
          direction: CameraLensDirection.front,
        );
      case 'camera_back':
        return CameraTestScreen(
          key: key,
          stepIndex: _index,
          onResult: _onResult,
          testId: 'camera_back',
          testName: 'Camera achter',
          direction: CameraLensDirection.back,
          testFlash: true,
        );
      case 'speaker':
        return SpeakerTestScreen(key: key, stepIndex: _index, onResult: _onResult);
      case 'microphone':
        return MicrophoneTestScreen(key: key, stepIndex: _index, onResult: _onResult);
      case 'vibration':
        return VibrationTestScreen(key: key, stepIndex: _index, onResult: _onResult);
      case 'buttons':
        return ButtonsTestScreen(key: key, stepIndex: _index, onResult: _onResult);
      case 'sensors':
        return _auto(key, def, AutoTests.sensors);
      case 'battery':
        return _auto(key, def, AutoTests.battery);
      case 'wifi':
        return _auto(key, def, AutoTests.wifi);
      case 'bluetooth':
        return _auto(key, def, AutoTests.bluetooth);
      case 'gps':
        return _auto(key, def, AutoTests.gps);
      case 'charging':
        return _auto(key, def, AutoTests.charging);
      default:
        // Zou niet mogen gebeuren; sla over.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _onResult(TestResult(
            testId: def.id,
            testName: def.name,
            status: TestStatus.skipped,
            details: 'Onbekende test',
          ));
        });
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
  }

  Widget _auto(Key key, TestDef def, Future<TestResult> Function() runner) {
    return AutoTestView(
      key: key,
      stepIndex: _index,
      testName: def.name,
      instruction: def.instruction,
      runner: runner,
      onResult: _onResult,
    );
  }
}
