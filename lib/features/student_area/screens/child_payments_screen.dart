import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/state/view_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../payments/widgets/month_picker.dart';
import '../../students/models/student.dart';
import '../cubit/child_data_cubit.dart';
import '../models/monthly_due.dart';
import '../repository/student_data_repository.dart';
import '../widgets/child_shell.dart';
import '../../../core/theme/app_palette.dart';

/// مدفوعات الطالب (أو الابن لولي الأمر): المطلوب والمدفوع والمتبقي لكل شهر.
class ChildPaymentsScreen extends StatelessWidget {
  const ChildPaymentsScreen({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => ChildDataCubit<List<MonthlyDue>>(
        () => sl<StudentDataRepository>().loadPayments(student),
      )..load(),
      child: ChildShell(
        current: ChildTab.home,
        isDetail: true,
        title: l10n.childPaymentsTitle,
        student: student,
        body: Builder(
          builder: (context) {
            final cubit = context.read<ChildDataCubit<List<MonthlyDue>>>();
            return BlocBuilder<
              ChildDataCubit<List<MonthlyDue>>,
              ViewState<List<MonthlyDue>>
            >(
              builder: (context, state) => AsyncView<List<MonthlyDue>>(
                state: state,
                onRetry: cubit.load,
                onRefresh: cubit.load,
                builder: (context, dues) => ListView(
                  padding: AppSpacing.screenPadding,
                  children: [for (final d in dues) _MonthCard(due: d)],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.due});

  final MonthlyDue due;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              monthLabel(l10n, due.year, due.monthNumber),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            _line(l10n, theme, l10n.childPaymentsRequired, due.requiredAmount),
            _line(l10n, theme, l10n.childPaymentsPaid, due.paidAmount),
            if (due.isSettled)
              Text(
                l10n.childPaymentsSettled,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.success,
                ),
              )
            else
              _line(l10n, theme, l10n.childPaymentsRemaining, due.remaining),
          ],
        ),
      ),
    );
  }

  Widget _line(AppLocalizations l10n, ThemeData theme, String label, int piasters) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: (theme.extension<AppPalette>() ?? AppPalette.light)
                .textSecondary,
          ),
        ),
        Text(formatMoney(l10n, piasters), style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
