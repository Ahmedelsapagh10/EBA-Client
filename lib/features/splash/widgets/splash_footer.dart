import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../core/utils/app_colors.dart';

class SplashFooter extends StatelessWidget {
  const SplashFooter({required this.progress, super.key});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final loadingLabel = 'loading'.tr();

    return ClipPath(
      clipper: const _SplashFooterClipper(),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary49, AppColors.primary, Color(0xFF15386E)],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Padding(
            padding: EdgeInsets.fromLTRB(
              32,
              0,
              32,
              math.max(bottomInset + 8, constraints.maxHeight * (46 / 210)),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'splash_description'.tr(),
                      style: const TextStyle(
                        color: Color(0xD9FFFFFF),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AnimatedBuilder(
                      animation: progress,
                      builder: (context, child) => LinearProgressIndicator(
                        value: progress.value,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(4),
                        trackGap: 0,
                        stopIndicatorRadius: 0,
                        color: AppColors.secondPrimary,
                        backgroundColor: const Color(0x33FFFFFF),
                        semanticsLabel: loadingLabel,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        spacing: 8,
                        textDirection: TextDirection.ltr,
                        children: [
                          for (final label in ['ISO 9001', 'IAF'])
                            DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0x66FFFFFF),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 1,
                                ),
                                child: Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xBFFFFFFF),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashFooterClipper extends CustomClipper<Path> {
  const _SplashFooterClipper();

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, size.height * .38)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_SplashFooterClipper oldClipper) => false;
}
