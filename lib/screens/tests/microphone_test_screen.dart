import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../models/test_result.dart';
import '../../widgets/pass_fail_bar.dart';
import '../../widgets/test_scaffold.dart';
import 'test_common.dart';

enum _MicPhase { idle, recording, playing, done }

class MicrophoneTestScreen extends StatefulWidget {
  final int stepIndex;
  final ResultCallback onResult;
  const MicrophoneTestScreen({
    super.key,
    required this.stepIndex,
    required this.onResult,
  });

  @override
  State<MicrophoneTestScreen> createState() => _MicrophoneTestScreenState();
}

class _MicrophoneTestScreenState extends State<MicrophoneTestScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  _MicPhase _phase = _MicPhase.idle;
  String? _path;
  String? _error;

  Future<void> _record() async {
    try {
      if (!await _recorder.hasPermission()) {
        setState(() => _error = 'Geen microfoontoestemming');
        return;
      }
      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/mic_test_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(), path: path);
      setState(() {
        _phase = _MicPhase.recording;
        _error = null;
      });
      await Future.delayed(const Duration(seconds: 3));
      final result = await _recorder.stop();
      _path = result ?? path;
      if (!mounted) return;
      await _playback();
    } catch (e) {
      if (mounted) {
        setState(() {
          _phase = _MicPhase.idle;
          _error = 'Opname mislukt: $e';
        });
      }
    }
  }

  Future<void> _playback() async {
    final path = _path;
    if (path == null || !File(path).existsSync()) {
      setState(() {
        _phase = _MicPhase.done;
        _error = 'Geen opname gevonden';
      });
      return;
    }
    setState(() => _phase = _MicPhase.playing);
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _phase = _MicPhase.done);
    });
    await _player.play(DeviceFileSource(path));
  }

  void _done(TestStatus status, String details) {
    widget.onResult(TestResult(
      testId: 'microphone',
      testName: 'Microfoon',
      status: status,
      details: details,
    ));
  }

  @override
  void dispose() {
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final busy = _phase == _MicPhase.recording || _phase == _MicPhase.playing;
    return TestScaffold(
      stepIndex: widget.stepIndex,
      testName: 'Microfoon',
      instruction: 'Neem 3 seconden op en luister. Hoor je je eigen stem?',
      footer: PassFailBar(
        passLabel: 'Ja, ik hoor mezelf',
        failLabel: 'Nee, geen opname',
        enabled: _phase == _MicPhase.done,
        onPass: () => _done(TestStatus.pass, 'Stem hoorbaar in opname'),
        onFail: () => _done(TestStatus.fail, 'Stem niet hoorbaar'),
        onSkip: () => _done(TestStatus.skipped, 'Overgeslagen'),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              switch (_phase) {
                _MicPhase.recording => Icons.mic,
                _MicPhase.playing => Icons.play_circle,
                _ => Icons.mic_none,
              },
              size: 96,
              color: const Color(0xFF2E7D32),
            ),
            const SizedBox(height: 12),
            Text(
              switch (_phase) {
                _MicPhase.recording => 'Bezig met opnemen… (3s)',
                _MicPhase.playing => 'Opname terugspelen…',
                _MicPhase.done => 'Klaar — beoordeel hieronder',
                _MicPhase.idle => 'Druk op opnemen',
              },
              style: const TextStyle(fontSize: 16),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Color(0xFFC62828))),
            ],
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: busy ? null : _record,
              icon: const Icon(Icons.fiber_manual_record),
              label: const Text('Neem 3 seconden op'),
            ),
          ],
        ),
      ),
    );
  }
}
