import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../core/state/view_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../students/models/student.dart';
import '../child_route_names.dart';
import '../cubit/child_data_cubit.dart';
import '../models/child_data.dart';
import '../repository/student_data_repository.dart';
import '../widgets/child_shell.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/theme/app_palette.dart';

/// جدول الطالب: حصصه بتواريخها، مع فلتر (الأسبوع الحالي / الجاي / الكل).
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => ChildDataCubit<List<SessionEntry>>(
        () => sl<StudentDataRepository>().loadSchedule(student),
      )..load(),
      child: ChildShell(
        current: ChildTab.schedule,
        title: l10n.areaScheduleTitle,
        student: student,
        actions: [
          IconButton(
            tooltip: l10n.classGroupsTitle,
            icon: const Icon(Icons.group_add_outlined),
            onPressed: () =>
                context.push(ChildRoutes.classGroups, extra: student),
          ),
        ],
        body: Builder(
          builder: (context) {
            final cubit = context.read<ChildDataCubit<List<SessionEntry>>>();
            return BlocBuilder<ChildDataCubit<List<SessionEntry>>,
                ViewState<List<SessionEntry>>>(
              builder: (context, state) => AsyncView<List<SessionEntry>>(
                state: state,
                onRetry: cubit.load,
                onRefresh: cubit.load,
                builder: (context, entries) =>
                    _ScheduleList(entries: entries),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ScheduleList extends StatefulWidget {
  const _ScheduleList({required this.entries});

  final List<SessionEntry> entries;

  @override
  State<_ScheduleList> createState() => _ScheduleListState();
}

class _ScheduleListState extends State<_ScheduleList> {
  WeekFilter _filter = WeekFilter.thisWeek;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shown = filterByWeek(widget.entries, _filter, DateTime.now());

    final children = <Widget>[
      FilterChips<WeekFilter>(
        options: {
          WeekFilter.thisWeek: l10n.filterThisWeek,
          WeekFilter.nextWeek: l10n.filterNextWeek,
          WeekFilter.all: l10n.filterAll,
        },
        selected: _filter,
        onSelected: (f) => setState(() => _filter = f),
      ),
    ];
    if (shown.isEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: Text(l10n.areaScheduleEmpty, textAlign: TextAlign.center),
        ),
      );
    }

    DateTime? currentDay;
    for (final e in shown) {
      final day = DateTime(e.when.year, e.when.month, e.when.day);
      if (day != currentDay) {
        currentDay = day;
        children.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              bottom: AppSpacing.xs,
            ),
            child: Text(
              '${l10n.weekdayName('d${day.weekday}')} - ${formatDate(l10n, day)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.group.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.scheduleTimeRange(
                    formatTime(l10n, e.when),
                    formatTime(l10n, e.end),
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
                if (e.group.subject.isNotEmpty)
                  Text(
                    e.group.subject,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
                if (e.group.room.isNotEmpty)
                  Text(
                    l10n.scheduleRoom(e.group.room),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    return ListView(padding: AppSpacing.screenPadding, children: children);
  }
}
