import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../core/state/view_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../groups/repository/groups_repository.dart';
import '../../payments/payment_route_names.dart';
import '../../payments/repositories/payments_repository.dart';
import '../../payments/widgets/month_picker.dart';
import '../../students/repository/students_repository.dart';
import '../../students/student_route_names.dart';
import '../cubit/admin_home_stats_cubit.dart';
import '../models/admin_home_stats.dart';
import '../../../core/theme/app_palette.dart';

/// كروت أرقام رئيسية الأدمن: عدد الطلاب · مدفوع · متأخر (الشهر الحالي).
/// الضغط على كارت الطلاب بيفتح قايمة الطلاب، وعلى المدفوع/المتأخر بيفتح
/// المدفوعات. لو التحميل فشل بنعرض رسالة صغيرة مع إعادة محاولة هنا بس.
class AdminStatsSection extends StatelessWidget {
  const AdminStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminHomeStatsCubit(
        sl<StudentsRepository>(),
        sl<GroupsRepository>(),
        sl<PaymentsRepository>(),
      )..load(),
      child: const _StatsView(),
    );
  }
}

class _StatsView extends StatelessWidget {
  const _StatsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return BlocBuilder<AdminHomeStatsCubit, ViewState<AdminHomeStats>>(
      builder: (context, state) {
        final stats = state is ViewSuccess<AdminHomeStats> ? state.data : null;
        final now = DateTime.now();
        final title = l10n.adminStatsTitle(
          monthLabel(l10n, stats?.year ?? now.year, stats?.month ?? now.month),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            switch (state) {
              ViewFailed(:final failure) => AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(failure.message),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: l10n.retry,
                      icon: Icons.refresh,
                      variant: AppButtonVariant.secondary,
                      expand: false,
                      onPressed: context.read<AdminHomeStatsCubit>().load,
                    ),
                  ],
                ),
              ),
              _ => IntrinsicHeight(
                child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _StatCard(
                      label: l10n.adminStatsStudents,
                      value: stats?.studentsCount,
                      color: AppColors.primary,
                      onTap: () => context.go(StudentRoutes.list),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _StatCard(
                      label: l10n.adminStatsPaid,
                      value: stats?.paidCount,
                      color: AppColors.success,
                      onTap: () => context.push(PaymentRoutes.list),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _StatCard(
                      label: l10n.adminStatsLate,
                      value: stats?.unpaidCount,
                      color: AppColors.error,
                      onTap: () => context.push(PaymentRoutes.list),
                    ),
                  ),
                ],
                ),
              ),
            },
          ],
        );
      },
    );
  }
}

/// كارت رقم واحد. [value] = null أثناء التحميل (بنعرض شرطة).
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int? value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value?.toString() ?? '—',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: context.palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
