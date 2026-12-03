import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../core/firestore_paths.dart';
import '../../../core/state/view_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/qr_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../linking/cubit/my_students_cubit.dart';
import '../../linking/link_route_names.dart';
import '../../linking/models/linked_student.dart';
import '../../linking/models/student_link.dart';
import '../../linking/repository/linking_repository.dart';
import '../child_route_names.dart';
import '../models/updates_args.dart';
import '../widgets/child_shell.dart';
import '../widgets/summary_cards.dart';
import '../../../core/theme/app_palette.dart';

/// رئيسية الطالب: كارت الـ QR + الحصة الجاية + الحضور + آخر نتيجة.
/// فك الربط بقى في شاشة "حسابي".
/// لو الحساب لسه مش مربوط: إدخال كود الربط أو طلب ربط من السنتر.
class StudentHomeScreen extends StatelessWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyStudentsCubit(sl<LinkingRepository>())..load(),
      child: const _StudentHomeView(),
    );
  }
}

class _StudentHomeView extends StatefulWidget {
  const _StudentHomeView();

  @override
  State<_StudentHomeView> createState() => _StudentHomeViewState();
}

class _StudentHomeViewState extends State<_StudentHomeView> {
  /// بيزيد مع كل سحب للتحديث عشان كروت الرئيسية تتحمّل من جديد.
  int _refreshTick = 0;

  Future<void> _link(BuildContext context) async {
    final cubit = context.read<MyStudentsCubit>();
    final ok = await context.push<bool>(
      LinkRoutes.enter,
      extra: LinkKind.student,
    );
    if (ok == true && !cubit.isClosed) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocConsumer<MyStudentsCubit, MyStudentsState>(
      listenWhen: (a, b) => b.failure != null && b.failure != a.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.failure!.message)));
      },
      builder: (context, state) {
        final cubit = context.read<MyStudentsCubit>();
        final view = state.view;
        final linked = view is ViewSuccess<List<LinkedStudent>>
            ? view.data.first.student
            : null;
        return ChildShell(
          current: ChildTab.home,
          title: l10n.homeStudentTitle,
          student: linked,
          actions: [
            if (linked != null)
              IconButton(
                tooltip: l10n.updatesBell,
                icon: const Icon(Icons.notifications_none),
                onPressed: () => context.push(
                  ChildRoutes.updates,
                  extra: UpdatesArgs(students: [linked], guardian: false),
                ),
              ),
          ],
          body: AsyncView<List<LinkedStudent>>(
            state: view,
            onRetry: cubit.load,
            onRefresh: () {
              setState(() => _refreshTick++);
              return cubit.load();
            },
            emptyMessage: l10n.areaNotLinked,
            emptyIcon: Icons.link_off,
            emptyAction: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  label: l10n.areaLinkStudentButton,
                  icon: Icons.link,
                  expand: false,
                  onPressed: () => _link(context),
                ),
              ],
            ),
            builder: (context, items) {
              final item = items.first;
              final s = item.student;
              return ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  Text(
                    l10n.studentGreeting(s.fullName),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  QrCard(
                    data: FirestoreIds.qr(s.centerId, s.id),
                    title: s.fullName,
                    subtitle: l10n.studentNumber(s.studentNo),
                    footer: Text(
                      l10n.studentQrHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: context.palette.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SummaryCards(
                    key: ValueKey('${s.id}-$_refreshTick'),
                    student: s,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: l10n.childPaymentsTitle,
                    icon: Icons.payments_outlined,
                    variant: AppButtonVariant.secondary,
                    onPressed: () =>
                        context.push(ChildRoutes.payments, extra: s),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
