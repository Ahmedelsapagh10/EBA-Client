import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_fonts.dart';
import 'loading_shimmer.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    this.title = '',
    this.onTap,
    this.isLoading = false,
    this.backgroundColor,
    this.foregroundColor,
    this.minimumHeight = 52,
    this.width,
    this.padding,
    this.borderRadius = 8,
    this.icon,
    this.iconSize = 20,
    this.trailingIcon,
    this.textStyle,
    this.gradient,
    this.boxShadow,
    this.tooltip,
  });

  final String title;
  final VoidCallback? onTap;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double minimumHeight;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final IconData? icon;
  final double iconSize;
  final IconData? trailingIcon;
  final TextStyle? textStyle;
  final Gradient? gradient;
  final List<BoxShadow>? boxShadow;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final resolvedBackgroundColor = backgroundColor ?? AppColors.primary;
    final resolvedForegroundColor = foregroundColor ?? AppColors.white;
    final isIconOnly = icon != null && title.isEmpty;
    final effectivePadding =
        padding ??
        (isIconOnly
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 12));

    final label = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        title,
        maxLines: 1,
        textAlign: TextAlign.center,
        textHeightBehavior: const TextHeightBehavior(
          applyHeightToFirstAscent: true,
          applyHeightToLastDescent: true,
        ),
        style:
            textStyle ??
            getBoldStyle(
              fontSize: 15,
              fontHeight: 1.4,
              color: resolvedForegroundColor,
            ),
      ),
    );

    Widget content;
    if (isLoading) {
      content = isIconOnly
          ? SizedBox.square(
              key: const ValueKey('button-icon-loading'),
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: resolvedForegroundColor,
              ),
            )
          : SizedBox(
              key: const ValueKey('button-loading'),
              height: 22,
              child: Center(
                child: LoadingShimmerBlock(
                  width: 78,
                  height: 10,
                  foregroundColor: resolvedForegroundColor,
                ),
              ),
            );
    } else if (isIconOnly) {
      content = Icon(
        icon,
        key: const ValueKey('button-icon'),
        size: iconSize,
        color: resolvedForegroundColor,
      );
    } else {
      content = Row(
        key: const ValueKey('button-title'),
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: width != null ? MainAxisSize.min : MainAxisSize.max,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: resolvedForegroundColor),
            const SizedBox(width: 8),
          ],
          if (trailingIcon != null) const SizedBox(width: 26),
          if (width != null)
            Flexible(child: label)
          else
            Expanded(child: Center(child: label)),
          if (trailingIcon != null)
            SizedBox(width: 26, child: Icon(trailingIcon, size: 22)),
        ],
      );
    }

    final useDecoration = gradient != null || boxShadow != null;
    final radius = BorderRadius.circular(borderRadius);
    final button = ElevatedButton(
      onPressed: isLoading ? null : onTap,
      style: ElevatedButton.styleFrom(
        minimumSize: Size(width ?? double.infinity, minimumHeight),
        fixedSize: width != null ? Size(width!, minimumHeight) : null,
        padding: effectivePadding,
        backgroundColor: useDecoration
            ? Colors.transparent
            : resolvedBackgroundColor,
        foregroundColor: resolvedForegroundColor,
        disabledBackgroundColor: useDecoration
            ? Colors.transparent
            : resolvedBackgroundColor.withValues(alpha: 0.6),
        disabledForegroundColor: resolvedForegroundColor,
        shadowColor: Colors.transparent,
        elevation: 0,
        tapTargetSize: width != null
            ? MaterialTapTargetSize.shrinkWrap
            : MaterialTapTargetSize.padded,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: content,
      ),
    );

    Widget result = useDecoration
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: gradient == null
                  ? (isLoading
                        ? resolvedBackgroundColor.withValues(alpha: 0.6)
                        : resolvedBackgroundColor)
                  : null,
              gradient: gradient,
              borderRadius: radius,
              boxShadow: boxShadow,
            ),
            child: ClipRRect(borderRadius: radius, child: button),
          )
        : button;

    if (tooltip != null && tooltip!.isNotEmpty) {
      result = Tooltip(message: tooltip!, child: result);
    }
    return result;
  }
}

class CustomTextButton extends StatelessWidget {
  const CustomTextButton({super.key, required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xff067d76),
        padding: EdgeInsets.zero,
        minimumSize: const Size(48, 48),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(title),
    );
  }
}
