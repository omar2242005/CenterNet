import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../core/theme/app_colors.dart';
import '../../../app/settings/preferences_card.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../centers/widgets/switch_center_button.dart';
import '../../linking/widgets/unlink_guardian_section.dart';
import '../../linking/widgets/unlink_student_section.dart';
import '../auth_route_names.dart';
import '../models/account_type.dart';
import '../models/app_user.dart';
import '../repository/auth_repository.dart';
import '../delete_account_action.dart';
import '../sign_out_action.dart';
import '../../../core/widgets/app_page.dart';

/// شاشة "حسابي": بيانات الحساب الأساسية + تسجيل الخروج.
/// متاحة لكل الأدوار (مش محتاجة سطر في حارس الصلاحيات).
class MyAccountScreen extends StatefulWidget {
  const MyAccountScreen({super.key});

  @override
  State<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends State<MyAccountScreen> {
  late Future<AppUser?> _profile = sl<AuthRepository>().loadProfile();

  /// الاسم المعتمد من السنتر (عضوية الموظف أو سجل الطالب) وبيتحدّث لايف.
  late final Stream<String?> _linkedName = sl<AuthRepository>()
      .watchLinkedName();

  /// بيفتح شاشة التعديل، ولو اتحفظ بيعيد تحميل البيانات.
  Future<void> _edit(AppUser user) async {
    final saved = await context.push<bool>(AuthRoutes.editContact, extra: user);
    if (saved == true && mounted) {
      // لازم block: setState اللي بيرجّع Future بيرمي assertion في debug
      // فالبيانات كانت بتفضل قديمة لحد ما الشاشة تتفتح تاني.
      setState(() {
        _profile = sl<AuthRepository>().loadProfile();
      });
    }
  }

  static String _typeLabel(AppLocalizations l10n, AccountType type) {
    return switch (type) {
      AccountType.admin => l10n.accountTypeAdmin,
      AccountType.teacher => l10n.accountTypeTeacher,
      AccountType.assistant => l10n.accountTypeAssistant,
      AccountType.staff => l10n.accountTypeStaff,
      AccountType.guardian => l10n.accountTypeGuardian,
      AccountType.student => l10n.accountTypeStudent,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppPage(
      title: l10n.myAccountTitle,
      body: FutureBuilder<AppUser?>(
        future: _profile,
        builder: (context, snap) {
          final user = snap.data;
          if (snap.hasError ||
              (user == null && snap.connectionState == ConnectionState.done)) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(l10n.myAccountLoadError),
              ),
            );
          }
          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              AppCard(
                child: Column(
                  children: [
                    StreamBuilder<String?>(
                      stream: _linkedName,
                      builder: (context, nameSnap) {
                        final linked = nameSnap.data;
                        return _InfoRow(
                          icon: Icons.person_outline,
                          label: l10n.myAccountName,
                          value: (linked != null && linked.isNotEmpty)
                              ? linked
                              : user.name,
                        );
                      },
                    ),
                    if (user.email.isNotEmpty)
                      _InfoRow(
                        icon: Icons.mail_outline,
                        label: l10n.myAccountEmail,
                        value: user.email,
                      ),
                    if (user.phone.isNotEmpty)
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: l10n.myAccountPhone,
                        value: user.phone,
                      ),
                    _InfoRow(
                      icon: Icons.badge_outlined,
                      label: l10n.myAccountType,
                      value: _typeLabel(l10n, user.accountType),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const PreferencesCard(),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: l10n.editContactAction,
                variant: AppButtonVariant.secondary,
                icon: Icons.edit_outlined,
                onPressed: () => _edit(user),
              ),
              if (user.accountType == AccountType.student ||
                  user.accountType == AccountType.teacher)
                SwitchCenterButton(accountType: user.accountType.wire),
              if (user.accountType == AccountType.student) ...[
                const SizedBox(height: AppSpacing.sm),
                const UnlinkStudentSection(),
              ],
              if (user.accountType == AccountType.guardian) ...[
                const SizedBox(height: AppSpacing.sm),
                const UnlinkGuardianSection(),
              ],
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.authSignOut,
                variant: AppButtonVariant.secondary,
                icon: Icons.logout,
                onPressed: () => confirmAndSignOut(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                onPressed: () => confirmAndDeleteAccount(context),
                icon: const Icon(Icons.delete_forever_outlined),
                label: Text(l10n.accountDeleteAction),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, color: context.palette.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.palette.textSecondary,
                  ),
                ),
                Text(value, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
