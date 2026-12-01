import 'package:flutter/material.dart';
import 'app_colors_extension.dart';

/// Helper class to access theme colors easily across the app
class ThemeHelper {
  const ThemeHelper._();

  /// Get app colors extension from the theme
  static AppColorsExtension colorsOf(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorsExtension>();
    if (colors == null) {
      throw Exception(
        'AppColorsExtension not found in ThemeData. '
        'Make sure it is added in ThemeData.extensions.',
      );
    }
    return colors;
  }
}
