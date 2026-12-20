import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';
import 'app_strings.dart';

TextStyle _getTextStyle({
  required double fontSize,
  double? fontHeight,
  required FontWeight fontWeight,
  required Color color,
}) {
  return TextStyle(
    height: fontHeight,
    fontSize: fontSize,
    fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
    color: color,
    fontWeight: fontWeight,
  );
}

// regular style 400
TextStyle getRegularStyle({
  Color? color,
  double? fontHeight,
  double? fontSize,
}) {
  return _getTextStyle(
    color: color ?? AppColors.black,
    fontWeight: FontWeight.w400,
    fontSize: fontSize ?? 18.sp,
    fontHeight: fontHeight,
  );
}

// bold style 700
TextStyle getBoldStyle({
  Color? color,
  double? fontHeight,
  double? fontSize,
  FontWeight? fontweight,
}) {
  return _getTextStyle(
    color: color ?? AppColors.black,
    fontWeight: fontweight ?? FontWeight.w700,
    fontSize: fontSize ?? 18.sp,
    fontHeight: fontHeight,
  );
}
