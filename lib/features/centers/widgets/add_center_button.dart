import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../linking/link_route_names.dart';
import '../../linking/models/student_link.dart';
import '../../staff/staff_route_names.dart';

/// وجهة "إضافة سنتر بكود" حسب نوع الحساب: المعلم بكود دعوة موظف، والطالب بكود
/// ربط. غير كده (مساعد، أدمن، ولي أمر) مفيش وجهة، فالزرار ما بيظهرش.
String? addCenterRoute(String? accountType) => switch (accountType) {
  'teacher' => StaffRoutes.join,
  'student' => LinkRoutes.enter,
  _ => null,
};

/// بيفتح شاشة إدخال الكود المناسبة ويرجّع بعد ما تخلص، عشان الشاشة اللي
/// فوقه تحدّث قايمة السناتر. بيرجع من غير ما يفتح حاجة لو مفيش وجهة.
Future<void> openAddCenter(BuildContext context, String? accountType) async {
  final route = addCenterRoute(accountType);
  if (route == null) return;
  if (accountType == 'student') {
    await context.push<bool>(route, extra: LinkKind.student);
  } else {
    await context.push<Object?>(route);
  }
}

/// زرار "إضافة سنتر بكود" لمعلم أو طالب مسجّل.
class AddCenterButton extends StatelessWidget {
  const AddCenterButton({
    super.key,
    required this.accountType,
    required this.onReturn,
  });

  final String? accountType;

  /// بيتنادى بعد الرجوع من شاشة الكود (نجحت أو لأ).
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    if (addCenterRoute(accountType) == null) return const SizedBox.shrink();
    return AppButton(
      label: AppLocalizations.of(context).addCenterAction,
      variant: AppButtonVariant.secondary,
      icon: Icons.add_business_outlined,
      onPressed: () async {
        await openAddCenter(context, accountType);
        if (context.mounted) onReturn();
      },
    );
  }
}
