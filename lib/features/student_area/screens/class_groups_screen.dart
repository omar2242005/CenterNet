import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../app/session_role.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../groups/models/group.dart';
import '../../groups/repository/groups_repository.dart';
import '../../home/models/home_destination.dart';
import '../../students/models/student.dart';
import '../cubit/class_groups_cubit.dart';
import '../repository/student_data_repository.dart';
import '../widgets/child_shell.dart';
import '../../../core/theme/app_palette.dart';

/// "مجموعات صفي": المجموعات النشطة لصف الطالب. الطالب بيدخل ويخرج بنفسه،
/// وولي الأمر بيشوف بس.
class ClassGroupsScreen extends StatelessWidget {
  const ClassGroupsScreen({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canJoin = sl<SessionRole>().value == HomeDestination.student;
    return BlocProvider(
      create: (_) => ClassGroupsCubit(
        sl<StudentDataRepository>(),
        sl<GroupsRepository>(),
        student,
        asGuardian: !canJoin,
      )..load(),
      child: ChildShell(
        current: ChildTab.schedule,
        isDetail: true,
        title: l10n.classGroupsTitle,
        student: student,
        body: BlocConsumer<ClassGroupsCubit, ClassGroupsState>(
          listenWhen: (a, b) => a.failure != b.failure && b.failure != null,
          listener: (context, state) => ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.failure!.message))),
          builder: (context, state) {
            final cubit = context.read<ClassGroupsCubit>();
            return AsyncView(
              state: state.view,
              onRetry: cubit.load,
              emptyMessage: student.grade.isEmpty
                  ? l10n.classGroupsNoGrade
                  : l10n.classGroupsEmpty,
              builder: (context, groups) => ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  for (final g in groups)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _GroupCard(
                        group: g,
                        joined: state.joinedIds.contains(g.id),
                        busy: state.busyId == g.id,
                        enabled: state.busyId == null,
                        canJoin: canJoin,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.joined,
    required this.busy,
    required this.enabled,
    required this.canJoin,
  });

  final Group group;
  final bool joined;
  final bool busy;
  final bool enabled;
  final bool canJoin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cubit = context.read<ClassGroupsCubit>();
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: context.palette.textSecondary,
    );
    final taken = group.studentIds.length;
    final capacity = group.capacity;
    final full = group.isFull(taken);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(group.name, style: theme.textTheme.titleMedium),
          if (group.teacherName.isNotEmpty)
            Text(l10n.classGroupTeacher(group.teacherName), style: muted),
          for (final s in group.slots)
            Text(
              '${l10n.weekdayName('d${s.weekday}')} ${l10n.scheduleTimeRange(formatMinutesOfDay(l10n, s.startMinutes), formatMinutesOfDay(l10n, s.startMinutes + s.durationMinutes))}',
              style: theme.textTheme.bodyLarge,
            ),
          Text(
            l10n.classGroupPrice(formatMoney(l10n, group.monthlyFee)),
            style: muted,
          ),
          Text(
            capacity == null
                ? l10n.classGroupEnrolled(taken)
                : l10n.classGroupSeats(taken, capacity),
            style: muted,
          ),
          if (canJoin) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: joined
                  ? l10n.classGroupLeave
                  : (full ? l10n.classGroupFull : l10n.classGroupJoin),
              isLoading: busy,
              onPressed: !enabled || (full && !joined)
                  ? null
                  : () => joined ? cubit.leave(group) : cubit.join(group),
            ),
          ],
        ],
      ),
    );
  }
}
