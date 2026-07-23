import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../models/test_result.dart';
import '../../widgets/pass_fail_bar.dart';
import '../../widgets/test_scaffold.dart';
import 'test_common.dart';

class CameraTestScreen extends StatefulWidget {
  final int stepIndex;
  final ResultCallback onResult;
  final String testId;
  final String testName;
  final CameraLensDirection direction;
  final bool testFlash;

  const CameraTestScreen({
    super.key,
    required this.stepIndex,
    required this.onResult,
    required this.testId,
    required this.testName,
    required this.direction,
    this.testFlash = false,
  });

  @override
  State<CameraTestScreen> createState() => _CameraTestScreenState();
}

class _CameraTestScreenState extends State<CameraTestScreen> {
  CameraController? _controller;
  String? _error;
  String? _photoPath;
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        setState(() {
          _error = 'Geen cameratoestemming';
          _initializing = false;
        });
        return;
      }
      final cameras = await availableCameras();
      final cam = cameras.firstWhere(
        (c) => c.lensDirection == widget.direction,
        orElse: () => cameras.isNotEmpty
            ? cameras.first
            : (throw CameraException('none', 'Geen camera gevonden')),
      );
      final controller = CameraController(
        cam,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (widget.testFlash) {
        try {
          await controller.setFlashMode(FlashMode.auto);
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Camera init mislukt: $e';
          _initializing = false;
        });
      }
    }
  }

  Future<void> _takePicture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final file = await controller.takePicture();
      if (!mounted) return;
      setState(() => _photoPath = file.path);
    } catch (e) {
      if (mounted) setState(() => _error = 'Foto mislukt: $e');
    }
  }

  void _done(TestStatus status, String details) {
    widget.onResult(TestResult(
      testId: widget.testId,
      testName: widget.testName,
      status: status,
      details: details,
    ));
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TestScaffold(
      stepIndex: widget.stepIndex,
      testName: widget.testName,
      instruction: widget.testFlash
          ? 'Controleer de preview en maak een foto (met flitser).'
          : 'Controleer de preview en maak een foto.',
      footer: PassFailBar(
        passLabel: 'Werkt / OK',
        failLabel: 'Defect',
        enabled: _photoPath != null || _error != null,
        onPass: () => _done(TestStatus.pass, 'Preview OK, foto gemaakt'),
        onFail: () => _done(
          TestStatus.fail,
          _error ?? 'Camera defect volgens medewerker',
        ),
        onSkip: () => _done(TestStatus.skipped, 'Overgeslagen'),
      ),
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_initializing) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _controller == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography, size: 72, color: Color(0xFFC62828)),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
          ],
        ),
      );
    }
    if (_photoPath != null) {
      return Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(_photoPath!), fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => setState(() => _photoPath = null),
            icon: const Icon(Icons.replay),
            label: const Text('Opnieuw'),
          ),
        ],
      );
    }
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _controller != null
                ? CameraPreview(_controller!)
                : const SizedBox.shrink(),
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: _takePicture,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Maak foto'),
        ),
      ],
    );
  }
}
