import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_colors.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.prefix,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final Widget? prefix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;

  static const fill = Color(0xfff9fbfe);
  static const border = Color(0xffcfdbea);
  static const focus = Color(0xff0b9388);
  static const radius = BorderRadius.all(Radius.circular(13));

  @override
  Widget build(BuildContext context) {
    const outline = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: border, width: 1.3),
    );
    return Semantics(
      label: label,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        cursorColor: focus,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: AppColors.primary49,
        ),
        decoration: InputDecoration(
          constraints: const BoxConstraints(minHeight: 57),
          filled: true,
          fillColor: fill,
          border: outline,
          enabledBorder: outline,
          focusedBorder: outline.copyWith(
            borderSide: const BorderSide(color: focus, width: 1.7),
          ),
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xff8190a7),
            fontSize: 18,
            fontWeight: FontWeight.w400,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          prefixIcon: prefix,
          prefixIconConstraints: const BoxConstraints(minHeight: 57),
        ),
      ),
    );
  }
}
