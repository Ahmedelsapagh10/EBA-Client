import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/utils/app_colors.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 330,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.splashBackground, Colors.white],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              top: -40,
              left: -60,
              child: Transform.rotate(
                angle: -14 * math.pi / 180,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary49, AppColors.primary],
                    ),
                  ),
                  child: SizedBox(width: 200, height: 130),
                ),
              ),
            ),
            Positioned(
              left: -constraints.maxWidth * .04,
              right: -constraints.maxWidth * .04,
              bottom: 4,
              child: Image.asset(
                'assets/images/login_building.jpg',
                fit: BoxFit.fitWidth,
                excludeFromSemantics: true,
              ),
            ),
            const Positioned(
              top: 50,
              left: 24,
              child: Text(
                'E · B · A',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
            ),
            Positioned(
              right: 26,
              top: 62,
              child: Hero(
                tag: 'app-logo',
                transitionOnUserGestures: true,
                child: Image.asset(
                  'assets/images/cpv_wordmark.png',
                  width: 128,
                  semanticLabel: 'CPV ARABIA',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
