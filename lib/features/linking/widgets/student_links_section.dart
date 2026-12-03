import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/state/view_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../students/models/student.dart';
import '../cubit/student_links_cubit.dart';
import '../models/student_link.dart';
import '../repository/linking_repository.dart';
import '../../../core/theme/app_palette.dart';

/// (أدمن) قسم "الحسابات المربوطة" في ملف الطالب: مين الحسابات (الطالب وأولياء
/// الأمور) المربوطة بيه، وزرار فك ربط لكل حساب. الطالب نفسه بيفضل في السنتر.
class StudentLinksSection extends StatelessWidget {
  const StudentLinksSection({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          StudentLinksCubit(sl<LinkingRepository>(), student)..load(),
      child: _StudentLinksView(student: student),
    );
  }
}

class _StudentLinksView extends StatelessWidget {
  const _StudentLinksView({required this.student});

  final Student student;

  Future<void> _unlink(BuildContext context, StudentLink link) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<StudentLinksCubit>();
    final ok = await showConfirmDialog(
      context,
      title: l10n.linkUnlinkTitle,
      message: l10n.linkedAccountUnlinkMessage(
        _accountName(l10n, link),
        student.fullName,
      ),
      confirmLabel: l10n.linkUnlink,
      destructive: true,
    );
    if (!ok) return;
    await cubit.unlink(link);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocConsumer<StudentLinksCubit, StudentLinksState>(
      listenWhen: (a, b) =>
          (b.failure != null && b.failure != a.failure) ||
          b.unlinkedCount > a.unlinkedCount,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.failure != null) {
          messenger.showSnackBar(
            SnackBar(content: Text(state.failure!.message)),
          );
        } else {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.linkedAccountUnlinked)),
          );
        }
      },
      builder: (context, state) {
        final view = state.view;
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.linkedAccountsTitle,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              switch (view) {
                ViewLoading() => const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ViewEmpty() => Text(
                    l10n.linkedAccountsEmpty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
                ViewFailed(:final failure) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        failure.message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            context.read<StudentLinksCubit>().load(),
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.retry),
                      ),
                    ],
                  ),
                ViewSuccess(:final data) => Column(
                    children: [
                      for (final link in data)
                        _LinkRow(
                          link: link,
                          unlinking: state.unlinkingId == link.id,
                          // مفيش فك ربط تاني وفك شغال.
                          onUnlink: state.busy
                              ? null
                              : () => _unlink(context, link),
                        ),
                    ],
                  ),
              },
            ],
          ),
        );
      },
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.link,
    required this.unlinking,
    required this.onUnlink,
  });

  final StudentLink link;
  final bool unlinking;
  final VoidCallback? onUnlink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isGuardian = link.kind == LinkKind.guardian;
    final kindLabel = isGuardian
        ? l10n.linkedAccountGuardian(link.relation ?? '')
        : l10n.linkedAccountStudent;
    final phone = link.userPhone;
    final subtitle = phone == null ? kindLabel : '$kindLabel · $phone';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            isGuardian ? Icons.family_restroom : Icons.school_outlined,
            color: context.palette.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _accountName(l10n, link),
                  style: theme.textTheme.bodyLarge,
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (unlinking)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              tooltip: l10n.linkUnlink,
              icon: const Icon(Icons.link_off),
              color: AppColors.error,
              onPressed: onUnlink,
            ),
        ],
      ),
    );
  }
}

/// اسم صاحب الحساب، أو "حساب بدون اسم" للروابط القديمة اللي اتعملت قبل ما
/// الاسم يتسجّل على الربط.
String _accountName(AppLocalizations l10n, StudentLink link) =>
    link.userName ?? l10n.linkedAccountNoName;
