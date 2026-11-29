import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../cubit/student_absence_cubit.dart';
import '../repository/group_attendance_repository.dart';
import '../student_absence_args.dart';

/// تفاصيل غياب طالب جوه مجموعته: كل حصة فاتت وحالته فيها (عرض بس).
class StudentAbsenceScreen extends StatelessWidget {
  const StudentAbsenceScreen({super.key, required this.args});

  final StudentAbsenceArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StudentAbsenceCubit(
        sl<GroupAttendanceRepository>(),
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
                      'غاب ${state.absentCount} من ${state.rows.length} حصة',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: AsyncView<List<StudentSessionRow>>(
                  state: state.view,
                  onRetry: context.read<StudentAbsenceCubit>().load,
                  emptyMessage: 'مفيش حصص فاتت لسه',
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

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _when(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final ampm = d.hour >= 12 ? 'م' : 'ص';
    return '${d.day}/${d.month}/${d.year} - $h:${_two(d.minute)} $ampm';
  }

  static String _label(AbsenceKind k) => switch (k) {
    AbsenceKind.absent => 'غائب',
    AbsenceKind.voided => 'غائب (حضور ملغي)',
    AbsenceKind.present => 'حضر',
    AbsenceKind.late => 'حضر متأخر',
    AbsenceKind.excused => 'غياب بعذر',
  };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Text(
              _when(row.at),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          StatusBadge(label: _label(row.kind)),
        ],
      ),
    );
  }
}