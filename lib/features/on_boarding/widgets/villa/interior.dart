import 'package:flutter/material.dart';
import 'projection.dart';
import 'facade.dart';

class Interior {
  const Interior(this.p);
  final VillaProjection p;
  void draw(bool bedroom) {
    final c = p.canvas;
    p.horizontal(0, () {
      final f = Facade(c);
      c.translate(-300, -212);
      f.stone(600, 424);
      const floor = Rect.fromLTWH(0, 0, 600, 424);
      c.drawRect(floor, wash(floor, [0x92775b40, 0x24c78954, 0x1a633514]));
      softShadow(c, const Offset(191, 228), 370, 358, 0xb1352922);
      softShadow(c, const Offset(471, 247), 250, 342, 0xaa513822);
    });
    // Keep the far walls in place while the near faces retract.
    final farZ = p.cos > 0 ? -212.0 : 212.0;
    final farX = p.sin > 0 ? 300.0 : -300.0;
    p.box(0, 0, farZ, 612, 180, 12, 0xffeee3d1);
    p.box(farX, 0, 0, 12, 180, 424, 0xfff1e9db);
    p.wall(
      x: -300,
      y: 180,
      z: farZ - farZ.sign * 6,
      side: false,
      paint: () {
        final f = Facade(c);
        f.glass(20, 20, 112, 149, 2);
        f.wood(163, 0, 200, 180);
        const art = Rect.fromLTWH(202, 28, 125, 80);
        shade(c, art, 0xff422918);
        shade(c, art.deflate(4), 0xfffaf5ef);
        c.drawRect(
          art.deflate(11),
          wash(art, [0xff7c9fa1, 0xfff3cf99, 0xff865e43]),
        );
        softShadow(c, const Offset(143, 92), 160, 203, 0xd5ffcf6c);
        f.glass(420, 20, 154, 149, 3);
      },
    );
    p.wall(
      x: farX - farX.sign * 6,
      y: 180,
      z: -212,
      side: true,
      paint: () {
        final f = Facade(c);
        f.glass(51, 20, 180, 147, 3);
        f.wood(289, 0, 62, 180);
      },
    );
    p.box(37, 0, farZ * .5, 14, 180, 205, 0xffe9dfcf);
    p.box(124, 0, farZ * .18, 182, 172, 12, 0xfff5e9d7);
    p.box(55, 0, -farZ * .65, 13, 180, 144, 0xffe2d7ca);
    p.wall(
      x: 36,
      y: 172,
      z: farZ * .18 + 6,
      side: false,
      paint: () {
        shade(c, const Rect.fromLTWH(15, 10, 150, 147), 0xffe5d6c5);
        const panel = Rect.fromLTWH(35, 20, 114, 101);
        c.drawRect(panel, wash(panel, [0xfff2cf91, 0xfffdf3db, 0xffaab8b9]));
        for (double i = 24; i < 162; i += 40) {
          shade(c, Rect.fromLTWH(i, 5, 4, 5), 0xfffffbed);
          softShadow(c, Offset(i, 16), 47, 73, 0xb8ffcd79);
        }
      },
    );
    if (bedroom) {
      p.box(-120, 0, 10, 251, 2, 270, 0xffb3a18a);
      p.box(-134, 0, -82, 196, 80, 15, 0xff987453);
      p.box(-134, 2, 16, 184, 30, 204, 0xff987c68);
      p.box(-134, 32, 16, 184, 18, 204, 0xfffff8ed);
      p.box(-134, 49, 54, 184, 6, 104, 0xff91aaae);
      for (final x in [-178.0, -90.0]) {
        p.box(x, 50, -51, 73, 14, 40, 0xfffffaf2);
      }
      p.box(-265, 0, -55, 46, 52, 46, 0xff81573c);
      p.box(-265, 52, -55, 5, 34, 5, 0xffb89362);
      p.box(-265, 80, -55, 35, 24, 35, 0xffffde86);
      softShadow(c, p.project(-265, 92, -55), 100, 118, 0x95ffe2a0);
      p.box(182, 0, 64, 112, 64, 62, 0xffb78a63);
      p.box(182, 64, 64, 116, 8, 70, 0xffefe6d9);
      p.box(182, 72, 64, 54, 6, 39, 0xffc2d5dc);
    } else {
      p.box(-142, 0, 10, 256, 3, 238, 0xffbaa895);
      p.box(-186, 3, -66, 206, 56, 63, 0xffdfc59c);
      p.box(-255, 3, 12, 67, 56, 159, 0xffdfc59c);
      for (final x in [-232.0, -161.0, -95.0]) {
        p.box(x, 59, -76, 58, 26, 27, 0xfff9eee1);
      }
      p.box(-119, 3, 54, 92, 32, 68, 0xff885c43);
      p.box(-117, 35, 51, 39, 5, 31, 0xfffcf4d3);
      p.box(-104, 40, 45, 16, 18, 16, 0xff718b67);
      for (final x in [95.0, 230.0]) {
        for (final z in [8.0, 96.0]) {
          p.box(x, 0, z, 38, 42, 43, 0xff805030);
          p.box(x, 42, z, 39, 6, 43, 0xffd2ad82);
        }
      }
      p.box(163, 0, 50, 42, 61, 68, 0xff704829);
      p.box(163, 61, 50, 110, 9, 192, 0xffc48d58);
      for (final z in [5.0, 95.0]) {
        for (final x in [126.0, 198.0]) {
          p.box(x, 70, z, 24, 3, 25, 0xfffef4db);
        }
      }
    }
  }
}
