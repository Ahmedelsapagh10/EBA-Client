import 'package:flutter/material.dart';
import 'projection.dart';

// Exterior elevations are painted in wall-local coordinates.
class Facade {
  const Facade(this.c);
  final Canvas c;
  void _panel(double x, double y, double w, double h, int color) =>
      shade(c, Rect.fromLTWH(x, y, w, h), color);
  void _gradient(
    double x,
    double y,
    double w,
    double h,
    List<int> colors, {
    bool horizontal = false,
  }) {
    final r = Rect.fromLTWH(x, y, w, h);
    c.drawRect(
      r,
      wash(
        r,
        colors,
        begin: horizontal ? Alignment.centerLeft : Alignment.topCenter,
        end: horizontal ? Alignment.centerRight : Alignment.bottomCenter,
      ),
    );
  }

  void stone(double w, double h, {bool shadow = false}) {
    _gradient(
      0,
      0,
      w,
      h,
      shadow
          ? [0xffa7aab0, 0xffd3cfc8, 0xffbcbabb]
          : [0xffefe6d8, 0xfffff8ed, 0xffe5d9c8],
    );
    for (double i = 0; i < h; i += 44) {
      _panel(0, i, w, .9, 0x55917f70);
      for (double j = (i % 88 == 0) ? 60 : 124; j < w; j += 128) {
        _panel(j, i, .9, 44, 0x55917f70);
      }
    }
  }

  void glass(double x, double y, double w, double h, int count) {
    _panel(x - 6, y - 6, w + 12, h + 12, 0xff273442);
    _gradient(x, y, w, h, [
      0xff1d344a,
      0xff52738a,
      0xff7593ac,
      0xff314963,
      0xff1c3045,
    ]);
    _gradient(x + w * .6, y, w * .4, h, [0x55ffe6b0, 0x42f4c697, 0x367e5f48]);
    for (int i = 0; i < 7; i++) {
      _panel(x + w * .65 + i * w * .045, y, w * .022, h, 0x33ffedda);
    }
    for (int i = 0; i < 2; i++) {
      final dx = x + 6 + i * w * .24;
      c.drawPath(
        Path()..addPolygon([
          Offset(dx, y),
          Offset(dx + w * .18, y),
          Offset(dx + w * .02, y + h),
          Offset(dx - w * .03, y + h),
        ], true),
        Paint()..color = const Color(0x20ffffff),
      );
    }
    for (int i = 0; i < 6; i++) {
      final shadeHeight = h * (.13 + .043 * ((i * 5) % 4));
      _panel(
        x + i * w / 6,
        y + h - shadeHeight,
        w / 6,
        shadeHeight,
        0x48323e4b,
      );
    }
    _gradient(x, y, w, 33, [0x9d102032, 0x00243e58]);
    for (int i = 1; i < count; i++) {
      _panel(x + i * w / count - 2, y, 5, h, 0xff182735);
      _panel(x + i * w / count + 2, y, 1, h, 0xffa7b9c3);
    }
    _panel(x, y + 24, w, 3, 0xff1b2d3e);
    _panel(x, y, w, 7, 0x60172231);
  }

  void wood(double x, double y, double w, double h) {
    _panel(x, y, w, h, 0xff472e22);
    for (double dx = x; dx < x + w - 7; dx += 11) {
      _gradient(dx, y, 8, h, [
        0xff765037,
        0xffdda26a,
        0xff976034,
      ], horizontal: true);
    }
  }

  void _light(double x, double y) {
    final r = Rect.fromCenter(center: Offset(x, y), width: 86, height: 86);
    c.drawOval(
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xbbffda89), Color(0x00ffbf60)],
        ).createShader(r),
    );
    _panel(x - 6, y - 3, 12, 6, 0xfffff8cc);
  }

  void front(bool upper) {
    stone(600, 180);
    if (upper) {
      _panel(28, 4, 254, 176, 0xff786450);
      glass(38, 15, 172, 158, 3);
      wood(218, 4, 63, 176);
      _panel(324, 24, 248, 156, 0xff65513f);
      glass(336, 35, 160, 138, 3);
      wood(506, 26, 64, 154);
      _light(382, 29);
      _light(472, 29);
      _light(100, 10);
      _light(168, 10);
      _panel(28, 130, 256, 49, 0x5273929e);
      _panel(28, 130, 256, 3, 0xff48555b);
      for (int i = 0; i < 4; i++) {
        _panel(30 + i * 83, 131, 2, 48, 0xff657477);
      }
    } else {
      _gradient(0, 0, 600, 58, [0x92654b36, 0x00654b36]);
      glass(25, 19, 172, 155, 3);
      _panel(244, 6, 121, 174, 0xff43362d);
      wood(252, 13, 103, 167);
      _gradient(254, 14, 99, 161, [0x940a1523, 0x22996341, 0x6645230e]);
      _panel(265, 86, 4, 51, 0xfff6d18c);
      glass(414, 19, 155, 155, 3);
      for (final x in [221.0, 389.0]) {
        _light(x, 83);
        _panel(x - 5, 74, 10, 17, 0xff263344);
        _light(x, 93);
      }
      _light(300, 7);
    }
  }

  void side(bool upper) {
    stone(424, 180, shadow: true);
    glass(20, 26, 124, 145, 2);
    wood(170, 0, 60, 180);
    glass(258, upper ? 14 : 26, 145, upper ? 158 : 145, 3);
    _gradient(0, 0, 424, 36, [0x55263040, 0x00263040]);
  }

  void back() {
    stone(600, 180);
    for (final x in [30.0, 238.0, 446.0]) {
      glass(x, 26, 120, 121, 2);
    }
  }
}
