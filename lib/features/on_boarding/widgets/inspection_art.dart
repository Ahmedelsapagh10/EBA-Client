import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'villa/projection.dart';

const _chrome = [0xff334863, 0xfffafcff, 0xffa4b2c3, 0xffffffff, 0xff526278];
const _teal = [0xff54fff0, 0xff12cec4, 0xff00a49f, 0xff026f7c];

void _disc(Canvas c, Offset center, double radius, List<int> colors) {
  final bounds = Rect.fromCircle(center: center, radius: radius);
  c.drawCircle(
    center,
    radius,
    wash(bounds, colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
  );
}

void drawLens(
  Canvas c,
  Offset center,
  double size, {
  VoidCallback? magnify,
  int? finding,
}) {
  c.save();
  c.translate(center.dx, center.dy);
  c.scale(size);
  c.save();
  c.rotate(-.69);
  const handle = Rect.fromLTWH(-27, 161, 54, 177);
  shade(c, const Rect.fromLTWH(-16, 119, 32, 68), 0xff708295);
  c.drawRRect(
    RRect.fromRectAndRadius(handle, const Radius.circular(18)),
    wash(
      handle,
      [0xff0a162f, 0xff345075, 0xff617da4, 0xff192a49, 0xff07142d],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ),
  );
  c.drawRect(
    const Rect.fromLTWH(-27, 171, 54, 14),
    wash(
      handle,
      _chrome,
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ),
  );
  c.restore();
  const zero = Offset.zero;
  _disc(c, const Offset(5, 8), 134, [0xff4f6881, 0xff062b39, 0xff447284]);
  _disc(c, zero, 134, _chrome);
  _disc(c, zero, 129, _teal);
  _disc(c, zero, 116, [0xff072833, 0xffacd3d9]);
  _disc(c, zero, 110, [0xffb7a89b, 0xfff5e7d4, 0xffdecbbc, 0xff9e958e]);
  final crack = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..color = const Color(0xff45372f);
  if (magnify != null) {
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: zero, radius: 110)));
    c.scale(1.65);
    c.translate(-center.dx, -center.dy);
    magnify();
    c.restore();
  } else if (finding == 1) {
    shade(c, const Rect.fromLTWH(-62, -62, 124, 124), 0xffbbaa97, radius: 14);
    shade(c, const Rect.fromLTWH(-62, -68, 124, 124), 0xfffdfaf2, radius: 14);
    for (final x in [-24.0, 24.0]) {
      shade(c, Rect.fromLTWH(x - 7, -6, 14, 30), 0xff303543, radius: 4);
    }
    shade(c, const Rect.fromLTWH(-12, -38, 24, 14), 0xff303543, radius: 4);
  } else if (finding == 2) {
    for (final o in [const Offset(-29, 0), const Offset(34, 16)]) {
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - 54)
          ..relativeCubicTo(-92, 126, 92, 126, 0, 0),
        wash(Rect.fromCircle(center: o, radius: 50), [0xff97e8eb, 0xff2679a6]),
      );
      c.drawCircle(
        o + const Offset(-10, 14),
        6,
        Paint()..color = Colors.white70,
      );
    }
  } else {
    c.drawPath(
      Path()
        ..moveTo(55, -94)
        ..lineTo(29, -62)
        ..lineTo(31, -39)
        ..lineTo(-17, -4)
        ..lineTo(-12, 29)
        ..lineTo(-45, 52)
        ..lineTo(-44, 69)
        ..lineTo(-68, 86),
      crack,
    );
    c.drawPath(
      Path()
        ..moveTo(-17, -4)
        ..lineTo(-47, -15)
        ..lineTo(-75, -10)
        ..lineTo(-101, -36)
        ..moveTo(-12, 29)
        ..lineTo(39, 59)
        ..lineTo(56, 53)
        ..lineTo(91, 60),
      crack..strokeWidth = 1.4,
    );
  }
  c.drawArc(
    Rect.fromCircle(center: zero, radius: 96),
    3.39,
    1.12,
    false,
    crack
      ..color = Colors.white70
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round,
  );
  c.restore();
}

void _tick(Canvas c, Offset center, double size) {
  c.drawPath(
    Path()
      ..moveTo(center.dx - size, center.dy)
      ..lineTo(center.dx - size * .28, center.dy + size * .67)
      ..lineTo(center.dx + size, center.dy - size * .76),
    Paint()
      ..strokeWidth = size * .45
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white,
  );
}

void drawSeal(Canvas c, double emphasis) {
  c.save();
  c.translate(809, 918);
  c.scale(1 + .1 * emphasis);
  softShadow(c, const Offset(8, 106), 380, 137, 0xb51a293f);
  _disc(c, const Offset(4, 14), 141, [0xff003350, 0xff087788, 0xff033254]);
  _disc(c, Offset.zero, 140, _chrome);
  _disc(c, Offset.zero, 136, _teal);
  _disc(c, Offset.zero, 123, [0xff04b6ad, 0xff04dad2, 0xff028283]);
  _tick(c, Offset.zero, 67);
  c.restore();
}

void drawReport(Canvas c, VoidCallback drawPreview, double progress) {
  c.save();
  c.translate(522, 532);
  c.rotate(-.147);
  const board = Rect.fromLTWH(-327, -432, 654, 882);
  final outline = RRect.fromRectAndRadius(board, const Radius.circular(48));
  c.drawRRect(
    outline.shift(const Offset(3, 14)),
    Paint()
      ..color = const Color(0x5520375b)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
  );
  for (int i = 12; i >= 0; i -= 3) {
    c.drawRRect(
      outline.shift(Offset(-i.toDouble(), i.toDouble())),
      wash(board, [0xff547296, 0xff07132a, 0xff203758]),
    );
  }
  c.drawRRect(
    outline,
    wash(
      board,
      [0xff526686, 0xff0e1e3a, 0xff203a64],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
  shade(c, const Rect.fromLTWH(-279, -345, 580, 735), 0xffbfcde5);
  shade(c, const Rect.fromLTWH(-290, -369, 580, 743), 0xfffdfdff);
  c.save();
  c.clipRect(const Rect.fromLTWH(-255, -315, 510, 314));
  c.drawRect(
    const Rect.fromLTWH(-255, -315, 510, 314),
    wash(const Rect.fromLTWH(-255, -315, 510, 314), [0xffb6cce6, 0xfff5faff]),
  );
  c.translate(0, -52);
  c.scale(.56);
  drawPreview();
  c.restore();
  const ring = Rect.fromLTWH(-219, 61, 126, 126);
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 32;
  c.drawArc(
    ring,
    0,
    math.pi * 2,
    false,
    paint..color = const Color(0xffd8e9f3),
  );
  c.drawArc(
    ring,
    -math.pi / 2,
    progress * 4.23,
    false,
    paint..shader = wash(ring, _teal).shader,
  );
  c.drawArc(
    ring,
    -math.pi / 2,
    -progress * 1.91,
    false,
    paint
      ..shader = null
      ..color = const Color(0xff204775),
  );
  for (int i = 0; i < 3; i++) {
    shade(c, Rect.fromLTWH(-38, 57 + i * 49, 270 - i * 34, 15), 0xffafbed4);
    shade(c, Rect.fromLTWH(-236, 233 + i * 47, 374 - i * 16, 14), 0xffafbed4);
    final rect = Rect.fromLTWH(192, 216 + i * 47, 37, 37);
    shade(c, rect, 0xff13b6ac, radius: 8);
    if (progress > .42 + i * .2) _tick(c, rect.center, 11);
  }
  for (int i = 0; i < 2; i++) {
    final offset = Offset(0, i == 0 ? 10 : 0);
    _disc(
      c,
      offset + const Offset(0, -462),
      56,
      i == 0 ? [0xff53657a, 0xff283247] : _chrome,
    );
    _disc(c, offset + const Offset(0, -466), 22, [0xff334053, 0xffeff5fc]);
    final clip = const Rect.fromLTWH(-147, -436, 294, 88).shift(offset);
    c.drawRRect(
      RRect.fromRectAndRadius(clip, const Radius.circular(18)),
      wash(clip, i == 0 ? [0xff222c42, 0xff606978] : _chrome),
    );
  }
  c.restore();
}
