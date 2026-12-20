import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

// Record fine foliage only once per onboarding route.
class Landscaping {
  Landscaping()
    : palm = _render(_palm, 360, 480),
      bush = _render(_bush, 100, 75);
  final ui.Image palm, bush;
  void dispose() {
    palm.dispose();
    bush.dispose();
  }

  static ui.Image _render(void Function(Canvas) draw, int width, int height) {
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder)..translate(width / 2, height - 5);
    draw(c);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(width, height);
    picture.dispose();
    return image;
  }

  void paint(Canvas c, ui.Image plant) {
    c.drawImage(
      plant,
      Offset(-plant.width / 2, 5 - plant.height.toDouble()),
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  static void _palm(Canvas c) {
    final bark = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i < 49; i++) {
      final x = math.sin(i / 22) * 10;
      final y = -i * 6.0;
      c.drawLine(
        Offset(x - 6, y),
        Offset(x + 5, y - 1),
        bark
          ..color = Color.lerp(
            const Color(0xff472e1e),
            const Color(0xff98714c),
            (i % 3) / 3,
          )!
          ..strokeWidth = 9,
      );
      c.drawLine(
        Offset(x + 1, y),
        Offset(x + 6, y - 3),
        bark
          ..color = const Color(0xffba8c5a)
          ..strokeWidth = 3,
      );
    }
    final random = math.Random(46);
    c.translate(9, -286);
    for (int i = 0; i < 23; i++) {
      final angle = i * 2.4;
      final length = 95 + random.nextDouble() * 58;
      final spread = length * math.cos(angle);
      final rise = 85 + random.nextDouble() * 115;
      final fall = rise * .9 + 65 * math.sin(angle);
      Offset leaf(double t) => Offset(spread * t, -rise * t + fall * t * t);
      final tint = Color.lerp(
        const Color(0xff38543a),
        const Color(0xff99a645),
        random.nextDouble(),
      )!;
      for (int k = 0; k < 29; k++) {
        final t = k / 30;
        final pos = leaf(t);
        c.drawLine(
          pos,
          leaf(t + .04),
          bark
            ..color = tint
            ..strokeWidth = 2.8,
        );
        for (final sign in [-1, 1]) {
          final color = Color.lerp(
            tint,
            const Color(0xffd1bf68),
            random.nextDouble() * .48,
          )!;
          final d = math.sin(math.pi * t) * sign * 23;
          c.drawLine(
            pos,
            leaf(t + .10) + Offset(d * math.sin(angle), d + 7),
            bark
              ..color = color
              ..strokeWidth = 1.65,
          );
        }
      }
    }
  }

  static void _bush(Canvas c) {
    final random = math.Random(91);
    for (int i = 0; i < 190; i++) {
      final angle = random.nextDouble() * math.pi;
      final r = math.sqrt(random.nextDouble());
      final p = Offset(42 * r * math.cos(angle), -r * 56 * math.sin(angle));
      c.drawOval(
        Rect.fromCenter(center: p, width: 8, height: 12),
        Paint()
          ..color = Color.lerp(
            const Color(0xff193c26),
            const Color(0xffbfca67),
            random.nextDouble() * .46 - p.dy / 118,
          )!,
      );
    }
  }
}
