import 'package:flutter/material.dart';

import '../../models/test_result.dart';
import 'test_common.dart';

class DisplayTestScreen extends StatefulWidget {
  final int stepIndex;
  final ResultCallback onResult;
  const DisplayTestScreen({
    super.key,
    required this.stepIndex,
    required this.onResult,
  });

  @override
  State<DisplayTestScreen> createState() => _DisplayTestScreenState();
}

class _DisplayTestScreenState extends State<DisplayTestScreen> {
  static const _colors = <(String, Color)>[
    ('Rood', Color(0xFFFF0000)),
    ('Groen', Color(0xFF00FF00)),
    ('Blauw', Color(0xFF0000FF)),
    ('Wit', Color(0xFFFFFFFF)),
    ('Zwart', Color(0xFF000000)),
  ];

  int _index = 0;
  final List<String> _defects = [];

  void _next() {
    if (_index < _colors.length - 1) {
      setState(() => _index++);
    } else {
      _finish();
    }
  }

  void _flagDefect() {
    _defects.add(_colors[_index].$1);
    _next();
  }

  void _finish() {
    final ok = _defects.isEmpty;
    widget.onResult(TestResult(
      testId: 'display',
      testName: 'Display kleuren',
      status: ok ? TestStatus.pass : TestStatus.fail,
      details: ok
          ? 'Geen dode pixels op alle kleuren'
          : 'Dode pixels/vlekken op: ${_defects.join(', ')}',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final (name, color) = _colors[_index];
    final onDark = color.computeLuminance() < 0.5;
    final fg = onDark ? Colors.white : Colors.black;
    return Scaffold(
      backgroundColor: color,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                '$name (${_index + 1}/${_colors.length}) — zie je dode pixels?',
                style: TextStyle(color: fg, fontSize: 16),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _flagDefect,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC62828),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Dode pixels zichtbaar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(_index < _colors.length - 1 ? 'OK, volgende' : 'OK, klaar'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
