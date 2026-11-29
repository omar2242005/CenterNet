import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/state/view_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../../groups/models/group.dart';
import '../../students/models/student.dart';
import '../cubit/join_group_cubit.dart';
import '../repository/group_requests_repository.dart';

/// طلب تسجيل في مجموعة (للطالب أو ولي الأمر): مجموعات صف الطالب المتاحة،
/// وبعد الطلب بتستنى موافقة الأدمن. الطالب مش بيتسجل فعليًا غير بعد القبول.
class JoinGroupScreen extends StatelessWidget {
  const JoinGroupScreen({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          JoinGroupCubit(sl<GroupRequestsRepository>(), student)..load(),
      child: const _JoinView(),
    );
  }
}

class _JoinView extends StatelessWidget {
  const _JoinView();

  Future<void> _request(BuildContext context, Group g) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = await context.read<JoinGroupCubit>().request(g);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          failure?.message ?? 'تم إرسال طلبك. هيتم التسجيل بعد موافقة السنتر.',
        ),
      ),
    );
  }

  Future<void> _cancel(BuildContext context, Group g) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = await context.read<JoinGroupCubit>().cancel(g);
    messenger.showSnackBar(
      SnackBar(content: Text(failure?.message ?? 'تم إلغاء الطلب.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JoinGroupCubit>();
    return AppPage(
      title: 'التسجيل في مجموعة',
      body: BlocBuilder<JoinGroupCubit, JoinGroupState>(
        builder: (context, state) {
          final ViewState<List<Group>> view = state.loading
              ? const ViewLoading<List<Group>>()
              : state.failure != null
                  ? ViewFailed<List<Group>>(state.failure!)
                  : listViewState<Group>(state.groups);
          return AsyncView<List<Group>>(
            state: view,
            onRetry: cubit.load,
            emptyMessage: cubit.student.grade.trim().isEmpty
                ? 'حدد الصف الدراسي للطالب الأول عشان تظهر المجموعات.'
                : 'مفيش مجموعات متاحة لصف ${cubit.student.grade} دلوقتي.',
            emptyIcon: Icons.groups_outlined,
            builder: (context, groups) => ListView.separated(
              padding: AppSpacing.screenPadding,
              itemCount: groups.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) {
                final g = groups[i];
                return _GroupTile(
                  group: g,
                  status: state.statusOf(g),
                  busy: state.busyGroupId == g.id,
                  disabled: state.busyGroupId != null,
                  onRequest: () => _request(context, g),
                  onCancel: () => _cancel(context, g),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    required this.group,
    required this.status,
    required this.busy,
    required this.disabled,
    required this.onRequest,
    required this.onCancel,
  });

  final Group group;
  final JoinStatus status;
  final bool busy;
  final bool disabled;
  final VoidCallback onRequest;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = [group.subject, group.room]
        .where((s) => s.trim().isNotEmpty)
        .join(' · ');
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(group.name, style: theme.textTheme.titleMedium),
              ),
              if (status == JoinStatus.pending)
                const StatusBadge(
                  label: 'بانتظار الموافقة',
                  tone: StatusTone.warning,
                ),
              if (status == JoinStatus.rejected)
                const StatusBadge(
                  label: 'تم الرفض',
                  tone: StatusTone.error,
                ),
            ],
          ),
          if (details.isNotEmpty)
            Text(
              details,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          if (status == JoinStatus.pending)
            AppButton(
              label: 'إلغاء الطلب',
              variant: AppButtonVariant.secondary,
              isLoading: busy,
              onPressed: disabled ? null : onCancel,
            )
          else
            AppButton(
              label: status == JoinStatus.rejected
                  ? 'إرسال الطلب مرة تانية'
                  : 'طلب التسجيل',
              icon: Icons.group_add_outlined,
              isLoading: busy,
              onPressed: disabled ? null : onRequest,
            ),
        ],
      ),
    );
  }
}
