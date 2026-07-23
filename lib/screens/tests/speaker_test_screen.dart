import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../models/test_result.dart';
import '../../widgets/pass_fail_bar.dart';
import '../../widgets/test_scaffold.dart';
import 'test_common.dart';

class SpeakerTestScreen extends StatefulWidget {
  final int stepIndex;
  final ResultCallback onResult;
  const SpeakerTestScreen({
    super.key,
    required this.stepIndex,
    required this.onResult,
  });

  @override
  State<SpeakerTestScreen> createState() => _SpeakerTestScreenState();
}

class _SpeakerTestScreenState extends State<SpeakerTestScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  Future<void> _play() async {
    try {
      setState(() => _playing = true);
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('tone_1khz.wav'), volume: 1.0);
    } catch (_) {}
  }

  Future<void> _stop() async {
    try {
      await _player.stop();
    } catch (_) {}
    if (mounted) setState(() => _playing = false);
  }

  Future<void> _done(TestStatus status, String details) async {
    await _stop();
    widget.onResult(TestResult(
      testId: 'speaker',
      testName: 'Speaker',
      status: status,
      details: details,
    ));
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TestScaffold(
      stepIndex: widget.stepIndex,
      testName: 'Speaker',
      instruction: 'Er speelt een 1kHz-toon. Hoor je het geluid?',
      footer: PassFailBar(
        passLabel: 'Ja, ik hoor het',
        failLabel: 'Nee, geen geluid',
        onPass: () => _done(TestStatus.pass, 'Toon hoorbaar'),
        onFail: () => _done(TestStatus.fail, 'Toon niet hoorbaar'),
        onSkip: () => _done(TestStatus.skipped, 'Overgeslagen'),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _playing ? Icons.volume_up : Icons.volume_off,
              size: 96,
              color: const Color(0xFF2E7D32),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _play,
              icon: const Icon(Icons.replay),
              label: const Text('Speel toon opnieuw'),
            ),
          ],
        ),
      ),
    );
  }
}
