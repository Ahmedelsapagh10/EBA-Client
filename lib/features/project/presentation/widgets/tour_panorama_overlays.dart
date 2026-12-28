import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_colors.dart';
import '../../data/model/inspection.dart';
import 'location_pin.dart';

class TourCompassBadge extends StatelessWidget {
  const TourCompassBadge({required this.yawDegrees, super.key});

  final double yawDegrees;

  @override
  Widget build(BuildContext context) {
    final normalized = ((yawDegrees % 360) + 360) % 360;
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .88),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.brandLight, width: 2.2),
        boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black26)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.rotate(
            angle: normalized * math.pi / 180,
            child: const Icon(
              Icons.navigation,
              size: 16,
              color: AppColors.primary49,
            ),
          ),
          Text(
            '${normalized.round()}°',
            textDirection: ui.TextDirection.ltr,
            style: const TextStyle(
              fontSize: 9,
              height: 1.05,
              fontWeight: FontWeight.w700,
              color: AppColors.primary49,
            ),
          ),
        ],
      ),
    );
  }
}

class TourPanoramaControls extends StatelessWidget {
  const TourPanoramaControls({
    required this.gyroEnabled,
    required this.isFullscreen,
    required this.onReset,
    required this.onToggleGyro,
    this.onToggleFullscreen,
    super.key,
  });

  final bool gyroEnabled;
  final bool isFullscreen;
  final VoidCallback onReset;
  final VoidCallback onToggleGyro;
  final VoidCallback? onToggleFullscreen;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary49.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'reset_view'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: onReset,
            icon: const Icon(
              Icons.center_focus_strong,
              size: 18,
              color: Colors.white,
            ),
          ),
          IconButton(
            tooltip: 'tour_gyro'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: onToggleGyro,
            icon: Icon(
              Icons.screen_rotation_outlined,
              size: 18,
              color: gyroEnabled ? AppColors.secondPrimary : Colors.white,
            ),
          ),
          if (onToggleFullscreen != null)
            IconButton(
              tooltip: (isFullscreen ? 'close' : 'tour_fullscreen').tr(),
              visualDensity: VisualDensity.compact,
              onPressed: onToggleFullscreen,
              icon: Icon(
                isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
                size: 20,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }
}

class TourRotateArrowButton extends StatelessWidget {
  const TourRotateArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Material(
        color: AppColors.primary49.withValues(alpha: .62),
        shape: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: IconButton(
            padding: EdgeInsets.zero,
            tooltip: tooltip,
            color: Colors.white,
            onPressed: onPressed,
            icon: Icon(icon, size: 24),
          ),
        ),
      ),
    );
  }
}

class TourEntranceHotspot extends StatelessWidget {
  const TourEntranceHotspot({
    required this.label,
    required this.differentFloor,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool differentFloor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: AppColors.primary49.withValues(alpha: .92),
        elevation: 4,
        shape: StadiumBorder(
          side: BorderSide(
            color: AppColors.secondPrimary.withValues(alpha: .95),
            width: 1.8,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Icon(
                  differentFloor
                      ? Icons.stairs_outlined
                      : Icons.door_front_door_outlined,
                  size: 15,
                  color: AppColors.secondPrimary,
                ),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward,
                  size: 13,
                  color: Colors.white70,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TourStepHotspot extends StatelessWidget {
  const TourStepHotspot({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.white.withValues(alpha: .9),
        elevation: 4,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.secondPrimary, width: 2.5),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(
              Icons.navigation_rounded,
              size: 20,
              color: AppColors.primary49,
            ),
          ),
        ),
      ),
    );
  }
}

class TourNotePin extends StatefulWidget {
  const TourNotePin({
    required this.note,
    required this.focused,
    required this.onTap,
    super.key,
  });

  final Observation note;
  final bool focused;
  final VoidCallback onTap;

  @override
  State<TourNotePin> createState() => _TourNotePinState();
}

class _TourNotePinState extends State<TourNotePin>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.focused ? 1200 : 1800),
  )..repeat();

  @override
  void didUpdateWidget(TourNotePin oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focused != widget.focused) {
      _pulse.duration = Duration(milliseconds: widget.focused ? 1200 : 1800);
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pinColor =
        widget.note.serverSeverityColor ?? widget.note.severity.color;
    final shortCode = widget.note.code.contains('-')
        ? widget.note.code.split('-').last
        : widget.note.code;
    final headSize = widget.focused ? 32.0 : 28.0;

    return Semantics(
      label: widget.note.code,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          width: 56,
          height: 58,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 2,
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, _) {
                    final t = _pulse.value;
                    final scale = 1.0 + t * (widget.focused ? 1.15 : 0.85);
                    final opacity = (1.0 - t) * (widget.focused ? 0.75 : 0.5);
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: headSize,
                        height: headSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.focused
                              ? Colors.transparent
                              : pinColor.withValues(alpha: opacity),
                          border: widget.focused
                              ? Border.all(
                                  color: Colors.white.withValues(
                                    alpha: opacity,
                                  ),
                                  width: 2.5,
                                )
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 2,
                child: CustomPaint(
                  size: Size(headSize + 4, headSize + 14),
                  painter: _TeardropPinPainter(
                    color: pinColor,
                    focused: widget.focused,
                  ),
                  child: SizedBox(
                    width: headSize + 4,
                    height: headSize + 4,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            shortCode,
                            textDirection: ui.TextDirection.ltr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeardropPinPainter extends CustomPainter {
  const _TeardropPinPainter({required this.color, required this.focused});

  final Color color;
  final bool focused;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final radius = (size.width - 4) / 2;
    final cy = radius + 2;
    final tipY = size.height - 1;

    final path = Path()
      ..moveTo(cx, tipY)
      ..lineTo(cx - radius * 0.65, cy + radius * 0.65)
      ..arcToPoint(
        Offset(cx + radius * 0.65, cy + radius * 0.65),
        radius: Radius.circular(radius),
        largeArc: true,
      )
      ..close();

    canvas.drawShadow(path, Colors.black, focused ? 5 : 3, false);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = focused ? 2.6 : 1.8,
    );
  }

  @override
  bool shouldRepaint(_TeardropPinPainter old) =>
      old.color != color || old.focused != focused;
}
