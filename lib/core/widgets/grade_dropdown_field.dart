import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../utils/school_grades.dart';

/// اختيار الصف من القايمة الموحدة ([SchoolGrades.all]) بدل الكتابة الحرة.
///
/// بيستخدمه فورم الطالب وفورم المجموعة. القيمة الفاضية ('' = بدون تحديد)
/// متاحة كأول اختيار، والحقل اختياري زي ما كان.
///
/// * [value]: الصف الحالي. لو نص حر قديم مش في القايمة (بيانات لسه ماتهاجرتش)
///   الحقل بيبدأ على "بدون تحديد" بدل ما يرمي assertion.
/// * [onChanged] بيرجّع الصف المختار، أو '' لو اختار "بدون تحديد".
class GradeDropdownField extends StatelessWidget {
  const GradeDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<String>(
      key: const ValueKey('grade-dropdown'),
      initialValue: SchoolGrades.selectable(value) ?? SchoolGrades.none,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        DropdownMenuItem<String>(
          value: SchoolGrades.none,
          child: Text(l10n.gradeNone),
        ),
        for (final g in SchoolGrades.all)
          DropdownMenuItem<String>(value: g, child: Text(g)),
      ],
      onChanged: enabled ? (v) => onChanged(v ?? SchoolGrades.none) : null,
    );
  }
}
