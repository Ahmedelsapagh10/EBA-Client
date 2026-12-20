import 'dart:math' as math;
import 'package:flutter/material.dart';

// Orthographic camera. Y is elevation, positive Z faces the entrance.
class VillaProjection {
  VillaProjection(this.canvas, double yaw, double pitch)
    : sin = math.sin(yaw),
      cos = math.cos(yaw),
      rise = math.sin(pitch),
      lift = math.cos(pitch);
  final Canvas canvas;
  final double sin, cos, rise, lift;

  Offset project(double x, double y, double z) =>
      Offset(x * cos + z * sin, (z * cos - x * sin) * rise - y * lift);

  void plane(Offset origin, Offset u, Offset v, VoidCallback paint) {
    final transform = Matrix4.identity()
      ..setEntry(0, 0, u.dx)
      ..setEntry(1, 0, u.dy)
      ..setEntry(0, 1, v.dx)
      ..setEntry(1, 1, v.dy)
      ..setEntry(0, 3, origin.dx)
      ..setEntry(1, 3, origin.dy);
    canvas.save();
    canvas.transform(transform.storage);
    paint();
    canvas.restore();
  }

  void horizontal(double y, VoidCallback paint) =>
      plane(project(0, y, 0), project(1, 0, 0), project(0, 0, 1), paint);

  void wall({
    required double x,
    required double y,
    required double z,
    required bool side,
    required VoidCallback paint,
  }) {
    final u = side ? project(0, 0, 1) : project(1, 0, 0);
    if (u.dx.abs() < .001) return;
    plane(project(x, y, z), u, Offset(0, lift), paint);
  }

  void box(
    double x,
    double y,
    double z,
    double width,
    double height,
    double depth,
    int color, {
    int? top,
  }) {
    final left = x - width / 2,
        right = x + width / 2,
        back = z - depth / 2,
        front = z + depth / 2;
    final a = project(left, y + height, back),
        b = project(right, y + height, back),
        c = project(right, y + height, front),
        d = project(left, y + height, front);
    final down = Offset(0, height * lift);
    final base = Color(color);
    void face(Offset start, Offset end, double light) {
      final tint = Color.lerp(base, const Color(0xff192c42), light)!;
      final paint = Paint()..color = tint;
      if (height > 20) {
        paint.shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(tint, const Color(0xffffe6c5), .17)!,
                tint,
                Color.lerp(tint, const Color(0xff3d322a), .23)!,
              ],
            ).createShader(
              Rect.fromLTWH(
                0,
                math.min(start.dy, end.dy),
                1,
                (start.dy - end.dy).abs() + down.dy,
              ),
            );
      }
      canvas.drawPath(
        Path()..addPolygon([start, end, end + down, start + down], true),
        paint,
      );
    }

    if (height > 0) {
      if (cos > 0) {
        face(d, c, .075);
      } else {
        face(b, a, .18);
      }
      if (sin > 0) {
        face(a, d, .27);
      } else {
        face(c, b, .17);
      }
    }
    canvas.drawPath(
      Path()..addPolygon([a, b, c, d], true),
      Paint()
        ..color = top != null
            ? Color(top)
            : Color.lerp(base, Colors.white, .16)!,
    );
  }
}

Paint wash(
  Rect rect,
  List<int> colors, {
  Alignment begin = Alignment.topCenter,
  Alignment end = Alignment.bottomCenter,
}) => Paint()
  ..shader = LinearGradient(
    begin: begin,
    end: end,
    colors: colors.map(Color.new).toList(),
  ).createShader(rect);

void shade(Canvas canvas, Rect bounds, int color, {double radius = 0}) {
  final path = RRect.fromRectAndRadius(bounds, Radius.circular(radius));
  canvas.drawRRect(path, Paint()..color = Color(color));
}

void softShadow(Canvas c, Offset center, double w, double h, int color) {
  c.save();
  c.translate(center.dx, center.dy);
  c.scale(w / 2, h / 2);
  c.drawCircle(
    Offset.zero,
    1,
    Paint()
      ..shader = RadialGradient(
        colors: [Color(color), Color(color).withAlpha(0)],
      ).createShader(const Rect.fromLTWH(-1, -1, 2, 2)),
  );
  c.restore();
}
