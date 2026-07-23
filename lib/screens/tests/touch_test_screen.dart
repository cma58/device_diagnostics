import 'package:flutter/material.dart';

import '../../models/test_result.dart';
import 'test_common.dart';

class TouchTestScreen extends StatefulWidget {
  final int stepIndex;
  final ResultCallback onResult;
  const TouchTestScreen({
    super.key,
    required this.stepIndex,
    required this.onResult,
  });

  @override
  State<TouchTestScreen> createState() => _TouchTestScreenState();
}

class _TouchTestScreenState extends State<TouchTestScreen> {
  static const int cols = 10;
  static const int rows = 18;
  final Set<int> _touched = {};
  Size _size = Size.zero;

  double get _coverage => _touched.length / (cols * rows);

  void _mark(Offset pos) {
    if (_size == Size.zero) return;
    final col = (pos.dx / _size.width * cols).floor().clamp(0, cols - 1);
    final row = (pos.dy / _size.height * rows).floor().clamp(0, rows - 1);
    final idx = row * cols + col;
    if (!_touched.contains(idx)) {
      setState(() => _touched.add(idx));
    }
  }

  void _finish() {
    final coverage = _coverage;
    final dead = cols * rows - _touched.length;
    final pass = coverage >= 0.90;
    widget.onResult(TestResult(
      testId: 'touch',
      testName: 'Touchscreen',
      status: pass ? TestStatus.pass : TestStatus.fail,
      details: pass
          ? 'Geen dode zones (${(coverage * 100).toStringAsFixed(0)}% dekking)'
          : '$dead niet-geraakte cellen — mogelijke dode zones (${(coverage * 100).toStringAsFixed(0)}% dekking)',
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _size = Size(constraints.maxWidth, constraints.maxHeight);
                  return GestureDetector(
                    onPanDown: (d) => _mark(d.localPosition),
                    onPanUpdate: (d) => _mark(d.localPosition),
                    child: CustomPaint(
                      painter: _GridPainter(
                        touched: _touched,
                        cols: cols,
                        rows: rows,
                      ),
                      size: Size.infinite,
                    ),
                  );
                },
              ),
            ),
            Positioned(
              top: 8,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Veeg over het HELE scherm',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    'Dekking: ${(_coverage * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => widget.onResult(TestResult(
                        testId: 'touch',
                        testName: 'Touchscreen',
                        status: TestStatus.skipped,
                        details: 'Overgeslagen',
                      )),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      child: const Text('Overslaan'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _finish,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Klaar / Beoordeel'),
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

class _GridPainter extends CustomPainter {
  final Set<int> touched;
  final int cols;
  final int rows;
  _GridPainter({required this.touched, required this.cols, required this.rows});

  @override
  void paint(Canvas canvas, Size size) {
    final cw = size.width / cols;
    final ch = size.height / rows;
    final fill = Paint()..color = const Color(0xFF2E7D32);
    final grid = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final idx in touched) {
      final row = idx ~/ cols;
      final col = idx % cols;
      canvas.drawRect(Rect.fromLTWH(col * cw, row * ch, cw, ch), fill);
    }
    for (int c = 0; c <= cols; c++) {
      canvas.drawLine(Offset(c * cw, 0), Offset(c * cw, size.height), grid);
    }
    for (int r = 0; r <= rows; r++) {
      canvas.drawLine(Offset(0, r * ch), Offset(size.width, r * ch), grid);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) =>
      old.touched.length != touched.length;
}
