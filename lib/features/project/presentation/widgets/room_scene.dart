import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../data/model/inspection.dart';
import 'location_pin.dart';

class RoomScene extends StatefulWidget {
  const RoomScene({
    required this.room,
    required this.notes,
    this.focus,
    this.doors = const [],
    this.onDoor,
    this.onPin,
    super.key,
  });
  final Room room;
  final List<Observation> notes;
  final Observation? focus;
  final List<Room> doors;
  final ValueChanged<Room>? onDoor;
  final ValueChanged<Observation>? onPin;
  @override
  State<RoomScene> createState() => _RoomSceneState();
}

class _RoomSceneState extends State<RoomScene> {
  late double _yaw = widget.focus?.viewpoint.dx ?? .125;
  @override
  void didUpdateWidget(RoomScene old) {
    super.didUpdateWidget(old);
    if (old.room != widget.room || old.focus != widget.focus) {
      _yaw = widget.focus?.viewpoint.dx ?? .125;
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) {
      final h = constraints.maxHeight;
      final width = constraints.maxWidth;
      final circumference = math.max(width * 1.5, h * 5);
      final panorama = widget.room.panorama;
      final doorWidth = math.min(
        h * .38,
        circumference / (widget.doors.length + 1) * .9,
      );
      double x(double angle) =>
          width / 2 + ((angle - _yaw + .5) % 1 - .5) * circumference;
      final left = width / 2 - _yaw * circumference;
      final interactive = widget.onPin != null;
      return GestureDetector(
        onHorizontalDragUpdate: interactive
            ? (d) =>
                  setState(() => _yaw = (_yaw - d.delta.dx / circumference) % 1)
            : null,
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              for (final offset in [-1, 0, 1])
                if (left + offset * circumference < width &&
                    left + (offset + 1) * circumference > 0)
                  Positioned(
                    left: left + offset * circumference,
                    width: circumference,
                    top: 0,
                    bottom: 0,
                    child: panorama == null
                        ? CustomPaint(painter: _Interior(widget.room.kind))
                        : Image.network(
                            panorama,
                            fit: BoxFit.fill,
                            frameBuilder: LoadingShimmer.imageFrame,
                            errorBuilder: (_, _, _) => const ColoredBox(
                              color: AppColors.primary49,
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.white,
                              ),
                            ),
                          ),
                  ),
              for (final (i, door) in widget.doors.indexed)
                Positioned(
                  left: x((i + .5) / widget.doors.length) - doorWidth / 2,
                  top: h * .29,
                  width: doorWidth,
                  height: h * .49,
                  child: Material(
                    color: panorama == null
                        ? const Color(0xff805b44)
                        : Colors.black45,
                    shape: const RoundedRectangleBorder(
                      side: BorderSide(color: Colors.white70, width: 3),
                    ),
                    child: InkWell(
                      onTap: () => widget.onDoor?.call(door),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.door_front_door_outlined,
                            color: Colors.white,
                          ),
                          Text(
                            door.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                            maxLines: 3,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              for (final n in widget.notes)
                Positioned(
                  left: x(n.viewpoint.dx) - 23,
                  top: (h * n.viewpoint.dy - 17).clamp(0, h - 34),
                  width: 46,
                  height: 34,
                  child: LocationPin(
                    note: n,
                    focused: n == widget.focus,
                    onPressed: interactive ? () => widget.onPin!(n) : null,
                  ),
                ),
              if (interactive)
                Positioned(
                  top: 6,
                  left: 8,
                  child: Chip(
                    label: Text(
                      '${(_yaw * 360).round()}°',
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _Interior extends CustomPainter {
  const _Interior(this.kind);
  final String kind;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 4, h = size.height;
    final paint = Paint();
    void panel(double x, double y, double width, double height, int color) {
      canvas.drawRect(
        Rect.fromLTWH(x * w, y * h, width * w, height * h),
        paint..color = Color(color),
      );
    }

    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(i * w, 0);
      panel(0, 0, 1, 1, 0xffede8df);
      panel(0, .77, 1, .23, 0xffc4b3a0);
      panel(0, .75, 1, .025, 0xff948475);
      panel(0, 0, 1, .16, 0xfff9f9f7);
      panel(0, .16, 1, .02, 0xffd2c8bc);
      panel(0, .18, .025, .57, 0xffded6cc);
      for (int k = 0; k < 8; k++) {
        canvas.drawLine(
          Offset(k * w / 8, h * .775),
          Offset((k - 4) * w / 6 + w / 2, h),
          paint..color = const Color(0x66837668),
        );
      }
      panel(0, .86, 1, .005, 0xffb09e89);
      panel(0, .96, 1, .005, 0xffb09e89);
      if (i.isEven) {
        panel(.26, .26, .48, .31, 0xffffffff);
        panel(.28, .28, .44, .27, 0xffb7d6e2);
        panel(.49, .28, .02, .27, 0xffffffff);
        panel(.23, .57, .54, .02, 0xffc5b9ab);
      } else {
        panel(.35, .29, .3, .14, 0xff526373);
        panel(.37, .31, .26, .10, 0xffafc6ba);
      }
      if (kind == 'living' || kind == 'bed') {
        panel(.16, .57, .68, .25, 0xff687c85);
        panel(.18, .67, .64, .12, 0xffabbec2);
        panel(.23, .59, .18, .1, 0xffe5ded1);
        panel(.59, .59, .18, .1, 0xffe5ded1);
      } else if (kind == 'wet' || kind == 'kitchen') {
        panel(.12, .55, .76, .25, 0xffaebeb9);
        for (int j = 0; j < 4; j++) {
          panel(.13 + j * .19, .57, .17, .21, 0xffe5ebe8);
        }
        panel(.09, .53, .82, .035, 0xff57676d);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Interior old) => old.kind != kind;
}
