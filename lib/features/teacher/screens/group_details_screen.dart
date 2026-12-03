import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../groups/models/group.dart';
import '../../students/models/student.dart';
import '../../students/repository/students_repository.dart';
import '../cubit/group_details_cubit.dart';
import '../repository/group_attendance_repository.dart';
import '../../../core/widgets/app_page.dart';
import 'package:go_router/go_router.dart';
import '../student_absence_args.dart';
import '../../../core/theme/app_palette.dart';

/// تفاصيل مجموعة: الطلبة وغياب كل واحد + زرار الامتحانات.
class GroupDetailsScreen extends StatelessWidget {
  const GroupDetailsScreen({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GroupDetailsCubit(
        sl<StudentsRepository>(),
        sl<GroupAttendanceRepository>(),
        group,
      )..load(),
      child: const _GroupDetailsView(),
    );
  }
}

class _GroupDetailsView extends StatelessWidget {
  const _GroupDetailsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<GroupDetailsCubit, GroupDetailsState>(
      builder: (context, state) {
        return AppPage(
          title: state.group.name,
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
                      l10n.groupStudentsSummary(
                        state.students.length,
                        state.sessionsCount,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: context.palette.textSecondary),
                    ),
                  ),
                ),
              Expanded(
                child: AsyncView<List<Student>>(
                  state: state.view,
                  onRetry: context.read<GroupDetailsCubit>().load,
                  onRefresh: context.read<GroupDetailsCubit>().load,
                  emptyMessage: l10n.groupNoStudents,
                  emptyIcon: Icons.school_outlined,
                  builder: (context, students) => ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: students.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                                        itemBuilder: (context, index) {
                      final s = students[index];
                      return _StudentRow(
                        student: s,
                        absences: state.absencesOf(s.id),
                        onTap: () => context.push(
                          StudentAbsenceRoute.path,
                          extra: StudentAbsenceArgs(
                            group: state.group,
                            student: s,
                          ),
                        ),
                      );
                    },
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

class _StudentRow extends StatelessWidget {
  const _StudentRow({
    required this.student,
    required this.absences,
    required this.onTap,
  });

  final Student student;
  final int absences;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: AppCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student.fullName, style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.studentNumber(student.studentNo),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            StatusBadge(label: l10n.groupAbsencesBadge(absences)),
          ],
        ),
      ),
    );
  }
}