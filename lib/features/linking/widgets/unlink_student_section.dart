import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../core/state/view_state.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/home_route_names.dart';
import '../cubit/my_students_cubit.dart';
import '../models/linked_student.dart';
import '../repository/linking_repository.dart';

/// زرار فك ربط الطالب بحسابه (بيظهر في "حسابي").
/// لو مفيش ربط نشط مبيظهرش حاجة.
class UnlinkStudentSection extends StatelessWidget {
  const UnlinkStudentSection({super.key});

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
    // نرجع للرئيسية عشان تتحمّل من جديد وتعرض "غير مربوط".
    if (context.mounted && cubit.state.failure == null) {
      context.go(HomeRoutes.student);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MyStudentsCubit, MyStudentsState>(
      listenWhen: (a, b) => b.failure != null && b.failure != a.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.failure!.message)),
        );
      },
      builder: (context, state) {
        final view = state.view;
        if (view is! ViewSuccess<List<LinkedStudent>>) {
          return const SizedBox.shrink();
        }
        final item = view.data.first;
        return AppButton(
          label: AppLocalizations.of(context).linkUnlink,
          icon: Icons.link_off,
          variant: AppButtonVariant.destructive,
          isLoading: state.busy,
          onPressed: () => _unlink(context, item),
        );
      },
    );
  }
}
