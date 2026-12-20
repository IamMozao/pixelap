import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import 'palette.dart';

class Pixelizer {
  static Future<img.Image> prepare(Uint8List bytes) => compute(_prepare, bytes);

  static img.Image _prepare(Uint8List bytes) {
    var im = img.decodeImage(bytes);
    if (im == null) throw Exception('Não consegui abrir essa imagem');
    im = img.bakeOrientation(im);
    final s = min(im.width, im.height);
    im = img.copyCrop(
      im,
      x: (im.width - s) ~/ 2,
      y: (im.height - s) ~/ 2,
      width: s,
      height: s,
    );
    return img.copyResize(
      im,
      width: 256,
      height: 256,
      interpolation: img.Interpolation.average,
    );
  }

  static final List<List<double>> _paletteLab = [
    for (final c in beadPalette) _lab(c.r.toDouble(), c.g.toDouble(), c.b.toDouble()),
  ];

  static List<int> quantize(img.Image square, int n, double vivid) {
    final small = img.copyResize(
      square,
      width: n,
      height: n,
      interpolation: img.Interpolation.average,
    );
    final out = List<int>.filled(n * n, 0);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final p = small.getPixel(x, y);
        double r = p.r.toDouble(), g = p.g.toDouble(), b = p.b.toDouble();
        if (p.a < 128) {
          r = g = b = 255;
        }
        final gray = 0.299 * r + 0.587 * g + 0.114 * b;
        r = (gray + (r - gray) * vivid).clamp(0, 255).toDouble();
        g = (gray + (g - gray) * vivid).clamp(0, 255).toDouble();
        b = (gray + (b - gray) * vivid).clamp(0, 255).toDouble();
        out[y * n + x] = _nearest(_lab(r, g, b));
      }
    }
    return out;
  }

  static int _nearest(List<double> lab) {
    var best = 0;
    var bestD = double.infinity;
    for (var i = 0; i < _paletteLab.length; i++) {
      final c = _paletteLab[i];
      final dl = lab[0] - c[0], da = lab[1] - c[1], db = lab[2] - c[2];
      final d = dl * dl + da * da + db * db;
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    return best;
  }

  static List<double> _lab(double r8, double g8, double b8) {
    double lin(double c) {
      c /= 255;
      return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();
    }

    final r = lin(r8), g = lin(g8), b = lin(b8);
    final x = (r * 0.4124564 + g * 0.3575761 + b * 0.1804375) / 0.95047;
    final y = r * 0.2126729 + g * 0.7151522 + b * 0.0721750;
    final z = (r * 0.0193339 + g * 0.1191920 + b * 0.9503041) / 1.08883;
    double f(double t) =>
        t > 0.008856 ? pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
    final fx = f(x), fy = f(y), fz = f(z);
    return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
  }
}
