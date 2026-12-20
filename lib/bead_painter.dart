import 'package:flutter/material.dart';

import 'models.dart';
import 'palette.dart';

class BeadGridPainter extends CustomPainter {
  BeadGridPainter({
    required this.project,
    this.highlight,
    this.showNumbers = false,
    this.labels = false,
  });

  final PixelProject project;
  final int? highlight;
  final bool showNumbers;
  final bool labels;

  static final Map<String, TextPainter> _textCache = {};

  static TextPainter _text(String s, double fontSize, Color color) {
    final key = '$s|${fontSize.toStringAsFixed(1)}|${color.hashCode}';
    return _textCache.putIfAbsent(key, () {
      final tp = TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontSize: fontSize,
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      return tp;
    });
  }

  static int? cellAt(Offset p, Size size, int n, bool labels) {
    final cell = size.width / (n + (labels ? 1 : 0));
    final m = labels ? cell : 0.0;
    final x = ((p.dx - m) / cell).floor();
    final y = ((p.dy - m) / cell).floor();
    if (x < 0 || y < 0 || x >= n || y >= n) return null;
    return y * n + x;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = project.size;
    final cell = size.width / (n + (labels ? 1 : 0));
    final m = labels ? cell : 0.0;
    final symbols = project.symbols;

    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (cell * 0.04).clamp(0.4, 1.5)
      ..color = Colors.black26;

    if (labels) {
      final fs = cell * 0.36;
      for (var i = 0; i < n; i++) {
        final tp = _text('${i + 1}', fs, Colors.black54);
        tp.paint(canvas,
            Offset(m + i * cell + (cell - tp.width) / 2, (cell - tp.height) / 2));
        tp.paint(canvas,
            Offset((cell - tp.width) / 2, m + i * cell + (cell - tp.height) / 2));
      }
    }

    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final i = y * n + x;
        final ci = project.cells[i];
        final bead = beadPalette[ci];
        final c = Offset(m + x * cell + cell / 2, m + y * cell + cell / 2);
        final r = cell * 0.45;
        final isDone = project.done.contains(i);
        final dimmed = highlight != null && highlight != ci;

        if (isDone) {
          fill.color = const Color(0xFFDADADA);
          canvas.drawCircle(c, r, fill);
          if (cell > 12) {
            final tp = _text('✓', cell * 0.45, const Color(0xFF9E9E9E));
            tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
          }
          continue;
        }

        fill.color = dimmed ? bead.color.withAlpha(45) : bead.color;
        canvas.drawCircle(c, r, fill);
        if (!dimmed && cell > 8) canvas.drawCircle(c, r, stroke);

        if (showNumbers && cell > 14) {
          final tp = _text(
            '${symbols[ci]}',
            cell * 0.42,
            dimmed ? Colors.black26 : bead.onColor,
          );
          tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
        } else if (!showNumbers && cell > 10 && !dimmed) {
          fill.color = Colors.white.withAlpha(110);
          canvas.drawCircle(c, r * 0.38, fill);
        }
      }
    }

    final guide = Paint()
      ..color = const Color(0xFFFF4D8D).withAlpha(170)
      ..strokeWidth = (cell * 0.06).clamp(0.6, 2.2);
    for (var k = 0; k <= n; k += 5) {
      final p = m + k * cell;
      canvas.drawLine(Offset(p, m), Offset(p, m + n * cell), guide);
      canvas.drawLine(Offset(m, p), Offset(m + n * cell, p), guide);
    }
  }

  @override
  bool shouldRepaint(covariant BeadGridPainter old) => true;
}
