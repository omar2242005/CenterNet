import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/utils/cairo_time.dart';
import '../../groups/group_route_names.dart';
import '../../groups/models/group.dart';
import '../../sessions/cubit/group_sessions_cubit.dart';
import '../../sessions/models/session.dart';
import '../../sessions/repository/sessions_repository.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/theme/app_palette.dart';

/// حصص مجموعة: القادمة (من النهارده) أو السابقة، توليد الأسابيع الجاية،
/// إلغاء، وفتح حضور أي حصة لمراجعته وتصحيحه.
class GroupSessionsScreen extends StatelessWidget {
  const GroupSessionsScreen({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GroupSessionsCubit(sl<SessionsRepository>(), group)..load(),
      child: _GroupSessionsView(group: group),
    );
  }
}

class _GroupSessionsView extends StatelessWidget {
  const _GroupSessionsView({required this.group});

  final Group group;

  void _openAttendance(BuildContext context, Session session) {
    context.push(
      GroupRoutes.sessionAttendancePath(session.id),
      extra: session,
    );
  }

  Future<void> _generate(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await context.read<GroupSessionsCubit>().generate();
    final failure = outcome.failure;
    if (failure != null) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    } else if (outcome.result != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.sessionsGenerateResult(
              outcome.result!.created,
              outcome.result!.skipped,
            ),
          ),
        ),
      );
    }
  }

  Future<void> _cancel(BuildContext context, Session session) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<GroupSessionsCubit>();
    final start = toCairoWallTime(session.startAt);
    final ok = await showConfirmDialog(
      context,
      title: l10n.sessionCancelTitle,
      message: l10n.sessionCancelMessage(formatDate(l10n, start)),
      confirmLabel: l10n.sessionCancelConfirm,
      destructive: true,
    );
    if (!ok) return;
    final failure = await cubit.cancel(session);
    if (failure != null) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  Future<void> _delete(BuildContext context, Session session) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<GroupSessionsCubit>();
    final start = toCairoWallTime(session.startAt);
    final ok = await showConfirmDialog(
      context,
      title: l10n.sessionDeleteTitle,
      message: l10n.sessionDeleteMessage(formatDate(l10n, start)),
      confirmLabel: l10n.sessionDeleteConfirm,
      destructive: true,
    );
    if (!ok) return;
    final failure = await cubit.deleteCancelled(session);
    messenger.showSnackBar(
      SnackBar(content: Text(failure?.message ?? l10n.sessionDeleted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<GroupSessionsCubit>();

    return AppPage(
      title: group.name,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              0,
            ),
            child: BlocBuilder<GroupSessionsCubit, GroupSessionsState>(
              buildWhen: (a, b) => a.scope != b.scope,
              builder: (context, state) => Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilterChips<SessionsScope>(
                  options: {
                    SessionsScope.upcoming: l10n.sessionsScopeUpcoming,
                    SessionsScope.past: l10n.sessionsScopePast,
                  },
                  selected: state.scope,
                  onSelected: cubit.setScope,
                ),
              ),
            ),
          ),
          // توليد الأسابيع الجاية له معنى في عرض "القادمة" بس.
          BlocBuilder<GroupSessionsCubit, GroupSessionsState>(
            buildWhen: (a, b) =>
                a.generating != b.generating || a.scope != b.scope,
            builder: (context, state) {
              if (state.scope != SessionsScope.upcoming) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: state.generating
                        ? null
                        : () => _generate(context),
                    icon: state.generating
                        ? const SizedBox(
                            width: AppSpacing.md,
                            height: AppSpacing.md,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(l10n.sessionsGenerateButton),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: BlocBuilder<GroupSessionsCubit, GroupSessionsState>(
              builder: (context, state) {
                return AsyncView<List<Session>>(
                  state: state.view,
                  onRetry: cubit.load,
                  onRefresh: cubit.load,
                  emptyMessage: state.scope == SessionsScope.past
                      ? l10n.sessionsPastEmpty
                      : l10n.sessionsEmpty,
                  emptyIcon: Icons.event_busy_outlined,
                  builder: (context, sessions) => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    itemCount: sessions.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) => _SessionTile(
                      session: sessions[index],
                      busy:
                          state.cancellingId != null ||
                          state.deletingId != null,
                      onAttendance: () =>
                          _openAttendance(context, sessions[index]),
                      deleting: state.deletingId == sessions[index].id,
                      onDelete: () => _delete(context, sessions[index]),
                      cancelling: state.cancellingId == sessions[index].id,
                      onCancel: () => _cancel(context, sessions[index]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.busy,
    required this.cancelling,
    required this.onCancel,
    required this.deleting,
    required this.onDelete,
    required this.onAttendance,
  });

  final Session session;

  /// إلغاء تاني شغال: كل الأزرار متعطلة.
  final bool busy;

  /// الإلغاء شغال على الحصة دي بالذات.
  final bool cancelling;
  final VoidCallback onCancel;

  /// المسح النهائي شغال على الحصة دي بالذات (للملغاة بس).
  final bool deleting;
  final VoidCallback onDelete;

  /// فتح حضور الحصة (مراجعة وتصحيح).
  final VoidCallback onAttendance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final start = toCairoWallTime(session.startAt);
    final end = toCairoWallTime(session.endAt);

    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.weekdayName('d${start.weekday}')} '
                  '${formatDate(l10n, start)}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${formatTime(l10n, start)} - ${formatTime(l10n, end)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: context.palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          StatusBadge(
            label: session.isCancelled
                ? l10n.sessionCancelledBadge
                : l10n.sessionScheduledBadge,
            tone: session.isCancelled ? StatusTone.error : StatusTone.info,
          ),
          IconButton(
            tooltip: l10n.sessionAttendanceAction,
            icon: const Icon(Icons.fact_check_outlined),
            onPressed: onAttendance,
          ),
          if (!session.isCancelled)
            cancelling
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: SizedBox(
                      width: AppSpacing.lg,
                      height: AppSpacing.lg,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    tooltip: l10n.sessionCancelAction,
                    icon: const Icon(Icons.cancel_outlined),
                    onPressed: busy ? null : onCancel,
                  )
          else
            deleting
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: SizedBox(
                      width: AppSpacing.lg,
                      height: AppSpacing.lg,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    tooltip: l10n.sessionDeleteAction,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: busy ? null : onDelete,
                  ),
        ],
      ),
    );
  }
}
