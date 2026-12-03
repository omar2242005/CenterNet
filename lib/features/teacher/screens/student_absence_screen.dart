import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/utils/cairo_time.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/student_absence_cubit.dart';
import '../repository/group_attendance_repository.dart';
import '../student_absence_args.dart';
import '../../../core/theme/app_palette.dart';

/// تفاصيل غياب طالب جوه مجموعته: كل حصة فاتت وحالته فيها (عرض بس).
class StudentAbsenceScreen extends StatelessWidget {
  const StudentAbsenceScreen({super.key, required this.args});

  final StudentAbsenceArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StudentAbsenceCubit(
        sl<GroupAttendanceSource>(),
        args.group,
        args.student,
      )..load(),
      child: _View(args: args),
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.args});

  final StudentAbsenceArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<StudentAbsenceCubit, StudentAbsenceState>(
      builder: (context, state) {
        return AppPage(
          title: args.student.fullName,
          body: Column(
            children: [
              if (!state.loading && state.failure == null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.absenceSummary(
                        state.absentCount,
                        state.rows.length,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.palette.textSecondary,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: AsyncView<List<StudentSessionRow>>(
                  state: state.view,
                  onRetry: context.read<StudentAbsenceCubit>().load,
                  onRefresh: context.read<StudentAbsenceCubit>().load,
                  emptyMessage: l10n.absenceNoSessions,
                  emptyIcon: Icons.event_busy_outlined,
                  builder: (context, rows) => ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: rows.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) => _SessionRow(row: rows[i]),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.row});

  final StudentSessionRow row;

  /// "9 نوفمبر 2026 - 5:00 م" بتوقيت القاهرة.
  static String _when(AppLocalizations l10n, DateTime at) {
    final cairo = toCairoWallTime(at);
    return l10n.absenceWhen(formatDate(l10n, cairo), formatTime(l10n, cairo));
  }

  static String _label(AppLocalizations l10n, AbsenceKind kind) =>
      switch (kind) {
        AbsenceKind.absent => l10n.attendanceStatusAbsent,
        AbsenceKind.voided => l10n.absenceVoidedLabel,
        AbsenceKind.present => l10n.attendanceStatusPresent,
        AbsenceKind.late => l10n.attendanceStatusLate,
        AbsenceKind.excused => l10n.attendanceStatusExcused,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Text(
              _when(l10n, row.at),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          StatusBadge(label: _label(l10n, row.kind)),
        ],
      ),
    );
  }
}