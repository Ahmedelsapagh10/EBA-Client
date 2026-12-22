import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_fonts.dart';
import 'loading_shimmer.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.title,
    this.onTap,
    this.isLoading = false,
    this.backgroundColor,
    this.foregroundColor,
    this.minimumHeight = 52,
    this.borderRadius = 8,
    this.trailingIcon,
    this.textStyle,
  });

  final String title;
  final VoidCallback? onTap;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double minimumHeight;
  final double borderRadius;
  final IconData? trailingIcon;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final resolvedBackgroundColor = backgroundColor ?? AppColors.primary;
    final resolvedForegroundColor = foregroundColor ?? AppColors.white;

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
    return ElevatedButton(
      onPressed: isLoading ? null : onTap,
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, minimumHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: resolvedBackgroundColor,
        foregroundColor: resolvedForegroundColor,
        disabledBackgroundColor: resolvedBackgroundColor.withValues(alpha: 0.6),
        disabledForegroundColor: resolvedForegroundColor,
        elevation: 0,
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: isLoading
            ? SizedBox(
                key: const ValueKey('button-loading'),
                height: 22,
                child: Center(
                  child: LoadingShimmerBlock(
                    width: 78,
                    height: 10,
                    foregroundColor: resolvedForegroundColor,
                  ),
                ),
              )
            : Row(
                key: const ValueKey('button-title'),
                children: [
                  if (trailingIcon != null) const SizedBox(width: 26),
                  Expanded(child: Center(child: label)),
                  if (trailingIcon != null)
                    SizedBox(width: 26, child: Icon(trailingIcon, size: 22)),
                ],
              ),
      ),
    );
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
