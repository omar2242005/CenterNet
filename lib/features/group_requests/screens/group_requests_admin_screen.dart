import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/group_requests_admin_cubit.dart';
import '../models/group_request.dart';
import '../repository/group_requests_repository.dart';

/// طلبات التسجيل في المجموعات (للأدمن): قبول = تسجيل فعلي، أو رفض.
class GroupRequestsAdminScreen extends StatelessWidget {
  const GroupRequestsAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GroupRequestsAdminCubit(sl<GroupRequestsRepository>())..load(),
      child: const _AdminView(),
    );
  }
}

class _AdminView extends StatelessWidget {
  const _AdminView();

  Future<void> _approve(BuildContext context, GroupRequest r) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = await context.read<GroupRequestsAdminCubit>().approve(r);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          failure?.message ?? 'تم تسجيل ${r.studentName} في ${r.groupName}.',
        ),
      ),
    );
  }

  Future<void> _reject(BuildContext context, GroupRequest r) async {
    final cubit = context.read<GroupRequestsAdminCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showConfirmDialog(
      context,
      title: 'رفض الطلب',
      message: 'رفض طلب ${r.studentName} للتسجيل في ${r.groupName}؟',
      confirmLabel: 'رفض',
      destructive: true,
    );
    if (!ok) return;
    final failure = await cubit.reject(r);
    messenger.showSnackBar(
      SnackBar(content: Text(failure?.message ?? 'تم رفض الطلب.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GroupRequestsAdminCubit>();
    return AppPage(
      title: AppLocalizations.of(context).adminGroupRequestsTitle,
      actions: [
        IconButton(
          tooltip: AppLocalizations.of(context).retry,
          icon: const Icon(Icons.refresh),
          onPressed: cubit.load,
        ),
      ],
      body: BlocBuilder<GroupRequestsAdminCubit, GroupRequestsAdminState>(
        builder: (context, state) {
          return AsyncView<List<GroupRequest>>(
            state: state.view,
            onRetry: cubit.load,
            emptyMessage: 'مفيش طلبات تسجيل معلّقة.',
            emptyIcon: Icons.how_to_reg_outlined,
            builder: (context, requests) => ListView.separated(
              padding: AppSpacing.screenPadding,
              itemCount: requests.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) => _RequestCard(
                request: requests[i],
                busy: state.busyId == requests[i].id,
                disabled: state.busyId != null,
                onApprove: () => _approve(context, requests[i]),
                onReject: () => _reject(context, requests[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.busy,
    required this.disabled,
    required this.onApprove,
    required this.onReject,
  });

  final GroupRequest request;
  final bool busy;
  final bool disabled;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final created = request.createdAt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(request.studentName, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'يطلب التسجيل في: ${request.groupName}',
            style: theme.textTheme.bodyLarge,
          ),
          if (created != null)
            Text(
              'بتاريخ ${formatDate(l10n, created)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'قبول',
                  icon: Icons.check,
                  isLoading: busy,
                  onPressed: disabled ? null : onApprove,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'رفض',
                  icon: Icons.close,
                  variant: AppButtonVariant.secondary,
                  onPressed: disabled ? null : onReject,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
