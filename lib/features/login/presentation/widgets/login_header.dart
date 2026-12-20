import 'package:flutter/material.dart';

import '../../../../core/utils/assets_manager.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xfff2f7fe), Colors.white],
          stops: [0, .34],
        ),
      ),
      child: SafeArea(
        bottom: false,
        minimum: EdgeInsets.only(top: compact ? 8 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          textDirection: TextDirection.ltr,
          children: [
            Padding(
              padding: EdgeInsets.only(right: 18, top: compact ? 4 : 16),
              child: Hero(
                tag: 'app-logo',
                transitionOnUserGestures: true,
                child: Image.asset(
                  ImageAssets.wordmark,
                  width: 113,
                  height: 33,
                  filterQuality: FilterQuality.high,
                  semanticLabel: 'CPV ARABIA · EBA',
                ),
              ),
            ),
            if (!compact)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 17, 24, 0),
                child: AspectRatio(
                  aspectRatio: 713 / 406,
                  child: Image.asset(
                    'assets/images/login_building.jpg',
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
