import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

class LoadingShimmer extends StatefulWidget {
  const LoadingShimmer({required this.child, this.foregroundColor, super.key});

  final Widget child;
  final Color? foregroundColor;

  static Widget imageFrame(
    BuildContext context,
    Widget image,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) => frame != null || wasSynchronouslyLoaded
      ? image
      : const LoadingShimmerBlock(height: double.infinity, radius: 0);

  @override
  State<LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  );
  bool _animate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (_animate && !_sweep.isAnimating) _sweep.repeat();
    if (!_animate) _sweep.stop();
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = widget.foregroundColor;
    final base =
        foreground?.withValues(alpha: .30) ??
        Color.alphaBlend(
          colors.onSurface.withValues(alpha: .13),
          colors.surface,
        );
    final highlight =
        foreground?.withValues(alpha: .85) ??
        Color.lerp(
          base,
          Colors.white,
          theme.brightness == Brightness.dark ? .14 : .65,
        )!;
    final direction = Directionality.of(context);

    return Semantics(
      label: 'loading'.tr(),
      liveRegion: true,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: _animate
            ? AnimatedBuilder(
                animation: _sweep,
                child: widget.child,
                builder: (_, child) {
                  final offset = _sweep.value * 3.2 - 1.6;
                  return ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => LinearGradient(
                      begin: AlignmentDirectional(offset - 1, 0),
                      end: AlignmentDirectional(offset + 1, 0),
                      colors: [base, highlight, base],
                      stops: const [.3, .5, .7],
                    ).createShader(bounds, textDirection: direction),
                    child: child,
                  );
                },
              )
            : ColorFiltered(
                colorFilter: ColorFilter.mode(base, BlendMode.srcIn),
                child: widget.child,
              ),
      ),
    );
  }
}

class LoadingShimmerBlock extends StatelessWidget {
  const LoadingShimmerBlock({
    required this.height,
    this.width = double.infinity,
    this.radius = 8,
    this.foregroundColor,
    super.key,
  });

  final double height;
  final double width;
  final double radius;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) => LoadingShimmer(
    foregroundColor: foregroundColor,
    child: ShimmerBlock(height: height, width: width, radius: radius),
  );
}

class ShimmerBlock extends StatelessWidget {
  const ShimmerBlock({
    required this.height,
    this.width = double.infinity,
    this.radius = 8,
    super.key,
  });

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: width,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}
