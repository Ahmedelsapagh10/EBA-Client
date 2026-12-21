import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../data/model/inspection.dart';

extension SeverityColor on Severity {
  Color get color => switch (this) {
    Severity.high => AppColors.red,
    Severity.mid => AppColors.warning09,
    Severity.low => AppColors.secondPrimary,
  };
}

extension SpecialtyColor on Specialty {
  Color get color => switch (this) {
    Specialty.arch => AppColors.primary,
    Specialty.str => const Color(0xff7a4fd0),
    Specialty.elec => const Color(0xffd9a200),
    Specialty.plumb => const Color(0xff1e88e5),
    Specialty.mech => AppColors.secondPrimary,
    Specialty.moist => const Color(0xff5b7fa6),
    Specialty.fire => AppColors.red,
  };
}

class LocationPin extends StatelessWidget {
  const LocationPin({
    required this.note,
    required this.focused,
    this.onPressed,
    super.key,
  });
  final Observation note;
  final bool focused;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
    label: note.code,
    button: onPressed != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Center(
        child: Container(
          decoration: BoxDecoration(
            color: note.severity.color,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: focused ? AppColors.primary49 : Colors.white,
              width: focused ? 3 : 1.5,
            ),
            boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black38)],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: FittedBox(
            child: Text(
              note.code.split('-').last,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 11,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
