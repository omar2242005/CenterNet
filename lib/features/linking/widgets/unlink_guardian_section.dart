import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../core/state/view_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/home_route_names.dart';
import '../cubit/my_students_cubit.dart';
import '../models/linked_student.dart';
import '../repository/linking_repository.dart';

/// فك ربط ولي الأمر بأبنائه (بيظهر في "حسابي"): صف لكل ابن مربوط.
/// لو مفيش ربط نشط مبيظهرش حاجة.
class UnlinkGuardianSection extends StatelessWidget {
  const UnlinkGuardianSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyStudentsCubit(sl<LinkingRepository>())..load(),
      child: const _UnlinkView(),
    );
  }
}

class _UnlinkView extends StatelessWidget {
  const _UnlinkView();

  Future<void> _unlink(BuildContext context, LinkedStudent item) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<MyStudentsCubit>();
    final ok = await showConfirmDialog(
      context,
      title: l10n.linkUnlinkTitle,
      message: l10n.linkUnlinkMessage(item.student.fullName),
      confirmLabel: l10n.linkUnlink,
      destructive: true,
    );
    if (!ok) return;
    await cubit.unlink(item);
    // نرجع للرئيسية عشان تتحمّل من جديد (لو آخر ابن بتعرض "مفيش أبناء").
    if (context.mounted && cubit.state.failure == null) {
      context.go(HomeRoutes.guardian);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return BlocConsumer<MyStudentsCubit, MyStudentsState>(
      listenWhen: (a, b) => b.failure != null && b.failure != a.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.failure!.message)));
      },
      builder: (context, state) {
        final view = state.view;
        if (view is! ViewSuccess<List<LinkedStudent>>) {
          return const SizedBox.shrink();
        }
        return Column(
          children: [
            for (final item in view.data)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.student.fullName,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.error,
                      ),
                      icon: const Icon(Icons.link_off),
                      label: Text(l10n.linkUnlink),
                      onPressed: state.busy
                          ? null
                          : () => _unlink(context, item),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
