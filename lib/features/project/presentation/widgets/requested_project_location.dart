import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';

class RequestedProjectLocation extends StatelessWidget {
  const RequestedProjectLocation({required this.coordinates, super.key});

  final String? coordinates;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 140,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              label: 'requested_location_preview'.tr(),
              child: CustomPaint(painter: _MapIllustration(dark)),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  child: Text(
                    coordinates?.trim().isNotEmpty == true ? coordinates! : '—',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 11, color: colors.textPrimary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapIllustration extends CustomPainter {
  const _MapIllustration(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 140);
    final paint = Paint()
      ..color = dark ? const Color(0xff26354a) : const Color(0xffe8eef5);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 360, 140), paint);
    paint
      ..color = dark ? const Color(0xff536079) : Colors.white
      ..strokeWidth = 10;
    canvas.drawLine(const Offset(90, 0), const Offset(120, 140), paint);
    canvas.drawLine(const Offset(250, 0), const Offset(230, 140), paint);
    for (final width in [10.0, 3.0]) {
      paint.strokeWidth = width;
      if (width == 3) paint.color = const Color(0xfff5d98b);
      canvas.drawLine(const Offset(0, 40), const Offset(360, 70), paint);
      canvas.drawLine(const Offset(0, 110), const Offset(360, 90), paint);
    }
    paint.color = dark ? const Color(0xff354d6c) : AppColors.brandLight;
    for (final block in const [
      Rect.fromLTWH(20, 50, 50, 30),
      Rect.fromLTWH(140, 10, 70, 45),
      Rect.fromLTWH(270, 15, 70, 40),
      Rect.fromLTWH(140, 90, 60, 40),
      Rect.fromLTWH(20, 115, 50, 20),
      Rect.fromLTWH(260, 100, 80, 35),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(block, const Radius.circular(4)),
        paint,
      );
    }
    canvas.drawCircle(
      const Offset(180, 62),
      22,
      paint..color = const Color(0x300da193),
    );
    final pin = Path()
      ..moveTo(180, 70)
      ..cubicTo(168, 56, 168, 40, 180, 40)
      ..cubicTo(192, 40, 192, 56, 180, 70)
      ..close();
    canvas.drawPath(pin, paint..color = AppColors.primary49);
    canvas.drawCircle(const Offset(180, 49), 4, paint..color = Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MapIllustration oldDelegate) =>
      dark != oldDelegate.dark;
}
