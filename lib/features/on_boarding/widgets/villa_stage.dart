import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../core/utils/app_strings.dart';
import 'scene_painter.dart';
import 'villa/landscaping.dart';

class VillaStage extends StatefulWidget {
  const VillaStage({
    required this.controller,
    required this.height,
    required this.child,
    super.key,
  });
  final PageController controller;
  final double height;
  final Widget child;
  @override
  State<VillaStage> createState() => _VillaStageState();
}

class _VillaStageState extends State<VillaStage>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController.unbounded(vsync: this);
  final _plants = Landscaping();
  Offset _lens = initialLens;
  int? _finding;
  bool _started = false;
  bool _review = false;
  bool get _reduce => MediaQuery.disableAnimationsOf(context);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && !_reduce) {
      _turn.value = -.55;
      _turn.animateTo(
        0,
        duration: const Duration(milliseconds: 950),
        curve: Curves.easeOutCubic,
      );
    }
    if (_reduce) _turn.stop();
    _started = true;
  }

  @override
  void dispose() {
    _turn.dispose();
    _plants.dispose();
    super.dispose();
  }

  void _rotate() {
    final target = _turn.value - math.pi / 2;
    if (_reduce) {
      _turn.value = target;
      return;
    }
    _turn.animateTo(
      target,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
  }

  void _inspect(int i) {
    setState(() {
      _finding = _finding == i ? null : i;
      _lens = _finding == null ? initialLens : markers[i];
    });
  }

  void _tap(int page) {
    if (page == 0) {
      _rotate();
    }
    if (page == 2) {
      setState(() => _review = !_review);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = Size(constraints.maxWidth, widget.height);
      final origin = ScenePainter.origin(size);
      final scale = ScenePainter.scaleFor(size);
      return AnimatedBuilder(
        animation: widget.controller,
        child: widget.child,
        builder: (context, child) {
          final raw = widget.controller.hasClients
              ? widget.controller.page ?? 0.0
              : 0.0;
          final page = (_reduce ? raw.roundToDouble() : raw).clamp(0.0, 2.0);
          final index = page.round();
          final settled = (page - index).abs() < .01;
          final hint = ['rotate', 'inspect', 'review'][index];
          return Stack(
            children: [
              SizedBox.fromSize(
                size: size,
                child: ClipRect(
                  child: RepaintBoundary(
                    child: TweenAnimationBuilder<double>(
                      duration: Duration(milliseconds: _reduce ? 0 : 360),
                      curve: Curves.easeInOut,
                      tween: Tween(end: _review ? 1.0 : 0.0),
                      builder: (_, review, _) => AnimatedBuilder(
                        animation: _turn,
                        builder: (_, _) => CustomPaint(
                          painter: ScenePainter(
                            page: page,
                            rotation: _turn.value,
                            lens: _lens,
                            plants: _plants,
                            review: review,
                            finding: _finding,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTapUp: (details) {
                    if (settled && details.localPosition.dy < widget.height) {
                      _tap(index);
                    }
                  },
                  child: child,
                ),
              ),
              if (settled && index == 0)
                Positioned.fromRect(
                  rect: Rect.fromLTWH(
                    origin.dx + 60 * scale,
                    origin.dy + 825 * scale,
                    880 * scale,
                    235 * scale,
                  ),
                  child: Semantics(
                    label: 'onboarding_$hint'.tr(),
                    button: true,
                    child: GestureDetector(
                      key: const ValueKey('rotate-villa'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _rotate,
                      onHorizontalDragUpdate: (d) =>
                          _turn.value += d.delta.dx / size.width * 2 * math.pi,
                    ),
                  ),
                ),
              if (settled && index == 1) ...[
                for (final (i, p) in markers.indexed)
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: origin + p * scale,
                      width: 48,
                      height: 48,
                    ),
                    child: Semantics(
                      label: _label(i),
                      button: true,
                      child: GestureDetector(
                        key: ValueKey('finding-$i'),
                        behavior: HitTestBehavior.translucent,
                        onTap: () => _inspect(i),
                      ),
                    ),
                  ),
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: origin + _lens * scale,
                    width: 270 * scale,
                    height: 270 * scale,
                  ),
                  child: Semantics(
                    label: 'onboarding_$hint'.tr(),
                    button: true,
                    child: GestureDetector(
                      key: const ValueKey('move-lens'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _inspect(_finding ?? 0),
                      onPanUpdate: (d) {
                        final pos = _lens + d.delta / scale;
                        setState(() {
                          _lens = Offset(
                            pos.dx.clamp(155, 815),
                            pos.dy.clamp(160, 785),
                          );
                          _finding = null;
                        });
                      },
                      onPanEnd: (_) {
                        for (final (i, p) in markers.indexed) {
                          if ((p - _lens).distance < 120) {
                            _inspect(i);
                            break;
                          }
                        }
                      },
                    ),
                  ),
                ),
                if (_finding != null)
                  Positioned(
                    bottom: constraints.maxHeight - widget.height + 6,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Chip(
                        avatar: Icon(
                          Icons.circle,
                          size: 12,
                          color: Color(markerColors[_finding!]),
                        ),
                        label: Text(
                          _label(_finding!),
                          style: const TextStyle(
                            fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
              if (settled && index == 2)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: origin + const Offset(809, 918) * scale,
                    width: 280 * scale,
                    height: 280 * scale,
                  ),
                  child: Semantics(
                    label: 'onboarding_$hint'.tr(),
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      key: const ValueKey('review-report'),
                      onTap: () => _tap(index),
                    ),
                  ),
                ),
            ],
          );
        },
      );
    },
  );

  String _label(int i) =>
      'onboarding_${['crack', 'electric', 'moisture'][i]}'.tr();
}
