import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'inspection_art.dart';
import 'villa/landscaping.dart';
import 'villa/projection.dart';
import 'villa/villa.dart';

const initialLens = Offset(735, 720);
const markers = [Offset(349, 723), Offset(372, 413), Offset(687, 376)];
const markerColors = [0xfff16a58, 0xffffaa18, 0xff00bdb3];

class ScenePainter extends CustomPainter {
  ScenePainter({
    required this.page,
    required this.rotation,
    required this.lens,
    required this.plants,
    required this.review,
    this.finding,
  });
  final double page, rotation, review;
  final int? finding;
  final Offset lens;
  final Landscaping plants;

  static double scaleFor(Size size) =>
      math.min(size.width / 1000, size.height / 1080);
  static Offset origin(Size size) =>
      size.center(Offset.zero) - const Offset(500, 540) * scaleFor(size);

  @override
  void paint(Canvas c, Size size) {
    final origin = ScenePainter.origin(size);
    c.save();
    c.translate(origin.dx, origin.dy);
    c.scale(scaleFor(size));
    final report = Curves.easeInOut.transform((page - 1).clamp(0, 1));
    final open = Curves.easeInOut.transform(
      math.min(page, 2 - page).clamp(0, 1),
    );
    final angle = (rotation + math.pi) % (2 * math.pi) - math.pi;
    final yaw = .50 + (page <= 1 ? angle * (1 - open) : 0) + open * .17;
    final pitch = .245 + open * .115;
    final base = Offset(
      490 - 211 * report - 117 * report * review,
      744 + 106 * open + 208 * report + 62 * report * review,
    );
    final scale = 1.024 - .046 * open - (.46 + .28 * review) * report;
    final camera = VillaProjection(c, yaw, pitch);
    final villa = Villa(camera, plants, open);

    if (report < 1) {
      c.save();
      c.translate(base.dx, base.dy + 28);
      camera.horizontal(0, () => _plan(c, 1 - report));
      c.restore();
    }
    if (report > 0) {
      c.save();
      c.translate(0, 1060 * (1 - report));
      c.translate(522, 532);
      c.rotate(.147 * report * review);
      c.translate(-522, -532);
      drawReport(
        c,
        () => Villa(VillaProjection(c, .48, .22), plants, 0).draw(),
        report,
      );
      c.restore();
    }

    void drawModel() {
      c.save();
      c.translate(base.dx, base.dy);
      c.scale(scale);
      softShadow(c, const Offset(0, 98), 982, 285, 0x5c1b3a62);
      villa.draw();
      if (report < 1) villa.blueprint(1 - report);
      c.restore();
    }

    drawModel();
    if (page < .72) _orbit(c, 1 - page / .72);
    if (open > 0) {
      for (final (i, p) in markers.indexed) {
        final center = Offset.lerp(const Offset(500, 540), p, open)!;
        final color = Color(markerColors[i]);
        c.drawCircle(
          center,
          35 * open,
          Paint()..color = color.withValues(alpha: .28),
        );
        c.drawCircle(center, 25 * open, Paint()..color = Colors.white);
        c.drawCircle(center, 17 * open, Paint()..color = color);
      }
      drawLens(
        c,
        Offset.lerp(const Offset(1010, 805), lens, open)!,
        open,
        finding: finding,
        magnify: finding == null && lens != initialLens && open > .98
            ? drawModel
            : null,
      );
    }
    if (report > 0) {
      c.save();
      c.translate(0, (1 - report) * 410);
      c.translate(63 * review, 43 * review);
      drawSeal(c, -3.6 * review);
      c.restore();
    }
    c.restore();
  }

  void _plan(Canvas c, double opacity) {
    final pen = Paint()
      ..strokeWidth = 1.55
      ..color = const Color(0xff4c9bc7).withValues(alpha: opacity * .24)
      ..style = PaintingStyle.stroke;
    for (int i = -12; i <= 12; i++) {
      final pos = i * 50.0;
      c.drawLine(Offset(pos, -590), Offset(pos, 590), pen);
      c.drawLine(Offset(-590, pos), Offset(590, pos), pen);
    }
    pen
      ..strokeWidth = 2.4
      ..color = const Color(0xff3087ba).withValues(alpha: opacity * .5);
    for (final s in [1.0, -1.0]) {
      c.drawRect(Rect.fromLTWH(s * 318 - 90, -228, 180, 540), pen);
      c.drawRect(Rect.fromLTWH(s * 318 - 82, -220, 164, 524), pen);
      c.drawRect(Rect.fromLTWH(-310, s * 262 - 90, 620, 180), pen);
      c.drawLine(Offset(s * 375, 260), Offset(s * 375, 442), pen);
    }
    c.drawLine(const Offset(-375, 399), const Offset(375, 399), pen);
  }

  void _orbit(Canvas c, double opacity) {
    final pen = Paint()
      ..color = const Color(0xff00b2b5).withValues(alpha: opacity)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const r = Rect.fromLTWH(88, 864, 824, 125);
    c.drawArc(r, -.64, 2.14, false, pen);
    c.drawArc(r, 1.7, 2.08, false, pen);
    c.drawPath(
      Path()
        ..moveTo(464, 990)
        ..lineTo(519, 960)
        ..lineTo(519, 1016)
        ..close(),
      pen..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(ScenePainter old) =>
      old.page != page ||
      old.rotation != rotation ||
      old.lens != lens ||
      old.review != review ||
      old.finding != finding ||
      old.plants != plants;
}
