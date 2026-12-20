import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'facade.dart';
import 'interior.dart';
import 'landscaping.dart';
import 'projection.dart';

class Villa {
  Villa(this.camera, this.plants, this.open);
  final VillaProjection camera;
  final Landscaping plants;
  final double open;
  Canvas get c => camera.canvas;
  double get level => 204 + open * 118;
  Offset point(double x, double y, double z) => camera.project(x, y, z);

  void draw({bool garden = true}) {
    final face = camera.cos >= 0;
    if (garden && !face) _garden();
    camera.box(0, -24, 0, 700, 24, 560, 0xffd9d6ce, top: 0xffeae5df);
    camera.box(0, -32, 0, 694, 8, 554, 0xffadb6c0);
    camera.horizontal(0, () {
      softShadow(c, const Offset(0, 22), 855, 704, 0xaa3d332a);
    });
    _storey(0, false);
    _storey(level, true);
    _roof();
    if (garden && face) _garden();
  }

  void _storey(double ground, bool upper) {
    c.save();
    c.translate(0, -ground * camera.lift);
    if (upper) {
      camera.box(0, -24, 0, 646, 24, 472, 0xfff7ede1);
    }
    if (open > 0) Interior(camera).draw(upper);
    if (open < 1) {
      final f = Facade(c);
      final front = camera.cos >= 0;
      final height = 180 * (1 - open);
      // Lower the two visible elevations, keeping the alignment to the slab.
      camera.wall(
        x: -300,
        y: height,
        z: front ? 212 : -212,
        side: false,
        paint: () {
          c.clipRect(Rect.fromLTWH(0, 0, 600, height));
          front ? f.front(upper) : f.back();
        },
      );
      camera.wall(
        x: camera.sin >= 0 ? -300 : 300,
        y: height,
        z: -212,
        side: true,
        paint: () {
          c.clipRect(Rect.fromLTWH(0, 0, 424, height));
          f.side(upper);
        },
      );
      if (front) {
        camera.box(2, 0, 219, 19, height, 14, 0xfff8eddf);
        camera.box(291, 0, 218, 18, height, 12, 0xffefe6da);
      }
    }
    c.restore();
  }

  void _roof() {
    final h = level * 2;
    camera.box(0, h - 24, 0, 646, 24, 472, 0xfff9eee1, top: 0xffc8cbd1);
    camera.horizontal(h, () {
      const bounds = Rect.fromLTWH(-310, -224, 620, 448);
      c.drawRect(
        bounds,
        wash(
          bounds,
          [0xff98a1af, 0xffe2e0dd, 0xffbcbec7],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );
      final stroke = Paint()
        ..color = const Color(0x2247576e)
        ..strokeWidth = 1;
      for (double z = -212; z < 222; z += 60) {
        c.drawLine(Offset(-310, z), Offset(310, z), stroke);
      }
      for (double x = -300; x < 310; x += 87) {
        c.drawLine(Offset(x, -220), Offset(x, 220), stroke);
      }
      c.drawRect(
        const Rect.fromLTWH(-310, -224, 620, 30),
        wash(const Rect.fromLTWH(-310, -224, 620, 30), [
          0x66505256,
          0x00505256,
        ]),
      );
    });
    for (final side in [-1, 1]) {
      camera.box(0, h, side * 229.0, 646, 26, 14, 0xfff9eee1);
      camera.box(side * 316.0, h, 0, 14, 26, 444, 0xfff9eee1);
    }
    if (open > .01) {
      for (final x in [-181.0, -70.0]) {
        camera.box(x, h, -80, 79, 42 * open, 60, 0xffacb7c2);
        for (int i = 0; i < 7; i++) {
          camera.box(x - 28 + i * 9, h + 42 * open, -80, 4, 1, 43, 0xff667587);
        }
      }
    }
  }

  void _garden() {
    for (int i = 0; i < 4; i++) {
      camera.box(
        3,
        -i * 5.0 - 4,
        232 + i * 14.0,
        145 + i * 8.0,
        5,
        16,
        0xffefe3d4,
      );
    }
    for (final x in [-191.0, 192.0]) {
      camera.box(x, 0, 253, 204, 23, 49, 0xfff3eadb, top: 0xff635844);
      for (int i = 0; i < 7; i++) {
        final pos = point(x - 85 + i * 28, 22, 253);
        c.save();
        c.translate(pos.dx, pos.dy);
        final size = .52 + (i % 3) * .16;
        c.scale(size, size);
        plants.paint(c, plants.bush);
        c.restore();
      }
    }
    for (final x in [-150.0, 180.0, -244.0]) {
      final pos = point(x, 23, 275);
      final bounds = Rect.fromCircle(center: pos, radius: 29);
      c.drawCircle(
        pos,
        29,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xffffefa7), Color(0x30ffe484), Color(0x00ffc267)],
          ).createShader(bounds),
      );
      c.drawCircle(pos, 3, Paint()..color = const Color(0xffffffd2));
    }
    final origin = point(239, 22, 239);
    if (open < 1) {
      c.save();
      c.translate(origin.dx, origin.dy);
      c.scale(.81 * (1 - open), 1.2 * (1 - open));
      plants.paint(c, plants.palm);
      c.restore();
    }
  }

  void blueprint(double amount) {
    final ink = Paint()
      ..color = const Color(0xff00aec5).withValues(alpha: amount * .8)
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke;
    if (open > .001) {
      ink.color = ink.color.withValues(alpha: open * .9);
      for (final x in [-317.0, 317.0]) {
        for (final z in [-230.0, 230.0]) {
          for (final base in [0.0, level]) {
            for (double y = base; y < base + level - 24; y += 15) {
              c.drawLine(
                point(x, y, z),
                point(x, math.min(y + 8, base + level - 24), z),
                ink,
              );
            }
          }
        }
      }
    }
    if (open > .35) return;
    amount *= 1 - open / .35;
    ink.color = ink.color.withValues(alpha: .8 * amount);
    final x = camera.sin >= 0 ? -300.0 : 300.0;
    c.drawPath(
      Path()..addPolygon([
        point(x, 0, -212),
        point(x, 0, 212),
        point(x, 408, 212),
        point(x, 408, -212),
      ], true),
      Paint()..color = const Color(0x999fe6ff).withValues(alpha: .47 * amount),
    );
    for (final h in [0.0, 12.0, 180.0, 204.0, 384.0, 408.0, 434.0]) {
      c.drawLine(point(x, h, -212), point(x, h, 212), ink);
    }
    for (final z in [-212.0, -180.0, -70.0, 42.0, 184.0, 212.0]) {
      c.drawLine(point(x, 0, z), point(x, 408, z), ink);
    }
  }
}
