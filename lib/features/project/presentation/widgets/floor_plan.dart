import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../data/model/inspection.dart';

import 'location_pin.dart';

class FloorPlan extends StatefulWidget {
  const FloorPlan({
    super.key,
    required this.rooms,
    required this.notes,
    this.selected,
    this.focus,
    this.onRoom,
    this.onPin,
  });
  final List<Room> rooms;
  final List<Observation> notes;
  final Room? selected;
  final Observation? focus;
  final ValueChanged<Room>? onRoom;
  final ValueChanged<Observation>? onPin;

  @override
  State<FloorPlan> createState() => _FloorPlanState();
}

class _FloorPlanState extends State<FloorPlan> {
  final _transform = TransformationController();
  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _zoom(double delta, Size size) {
    final center = size.center(Offset.zero);
    final scene = _transform.toScene(center);
    final target = (_transform.value.getMaxScaleOnAxis() + delta).clamp(
      1.0,
      3.0,
    );
    _transform.value = Matrix4.identity()
      ..translateByDouble(
        (center.dx - target * scene.dx).clamp(size.width * (1 - target), 0.0),
        (center.dy - target * scene.dy).clamp(size.height * (1 - target), 0.0),
        0,
        1,
      )
      ..scaleByDouble(target, target, 1, 1);
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.5,
    child: LayoutBuilder(
      builder: (context, c) {
        final size = c.biggest;
        final w = size.width, h = size.height;
        final interactive = widget.onPin != null || widget.onRoom != null;
        final plan = Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xffdee8ef)),
            for (final r in widget.rooms)
              Positioned(
                left: w * r.bounds.left,
                top: h * r.bounds.top,
                width: w * r.bounds.width,
                height: h * r.bounds.height,
                child: GestureDetector(
                  onTap: widget.onRoom == null ? null : () => widget.onRoom!(r),
                  child: Container(
                    decoration: BoxDecoration(
                      color: r == widget.selected
                          ? const Color(0xffa7e3dc)
                          : const Color(0xfffafbfe),
                      border: Border.all(
                        color: AppColors.primary49,
                        width: 1.3,
                      ),
                    ),
                    padding: const EdgeInsets.all(4),
                    alignment: Alignment.topCenter,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        r.name,
                        style: const TextStyle(
                          color: AppColors.primary49,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            for (final n in widget.notes)
              Positioned(
                left: (w * n.planPoint.dx - 15).clamp(0, w - 30),
                top: (h * n.planPoint.dy - 12).clamp(0, h - 24),
                width: 30,
                height: 24,
                child: LocationPin(
                  note: n,
                  focused: n == widget.focus,
                  onPressed: widget.onPin == null
                      ? null
                      : () => widget.onPin!(n),
                ),
              ),
          ],
        );
        if (!interactive) return plan;
        return Stack(
          children: [
            InteractiveViewer(
              transformationController: _transform,
              maxScale: 3,
              child: plan,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Material(
                color: Colors.black54,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final entry in [
                      ('zoom_in', Icons.add, .5),
                      ('zoom_out', Icons.remove, -.5),
                      ('reset_view', Icons.center_focus_strong, 0.0),
                    ])
                      IconButton(
                        tooltip: entry.$1.tr(),
                        visualDensity: VisualDensity.compact,
                        color: Colors.white,
                        icon: Icon(entry.$2),
                        onPressed: () => _zoom(entry.$3, size),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
