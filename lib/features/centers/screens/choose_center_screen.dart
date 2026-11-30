import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../app/session_role.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_route_names.dart';
import '../cubit/choose_center_cubit.dart';
import '../models/user_centers.dart';
import '../repository/my_centers_repository.dart';
import '../widgets/add_center_button.dart';

/// اختيار السنتر الحالي لحساب في أكتر من سنتر (معلم أو طالب).
/// بيظهر بعد تسجيل الدخول، وكمان من "تبديل السنتر" في حسابي.
class ChooseCenterScreen extends StatelessWidget {
  const ChooseCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChooseCenterCubit(sl<MyCentersRepository>())..load(),
      child: const _ChooseCenterView(),
    );
  }
}

class _ChooseCenterView extends StatelessWidget {
  const _ChooseCenterView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ChooseCenterCubit, ChooseCenterState>(
      listenWhen: (a, b) =>
          b.done || (b.failure != null && a.failure != b.failure),
      listener: (context, state) {
        if (state.done) {
          sl<SessionRole>().confirmCenter();
          // الـ gate بيحدد الوجهة من جديد على السنتر الجديد.
          context.go(AuthRoutes.signedIn);
        } else if (state.failure != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.failure!.message)));
        }
      },
      builder: (context, state) {
        final cubit = context.read<ChooseCenterCubit>();
        return AppPage(
          title: l10n.chooseCenterTitle,
          body: AsyncView<MyCenters>(
            state: state.view,
            onRetry: cubit.load,
            emptyMessage: l10n.chooseCenterEmpty,
            builder: (context, data) => ListView(
              padding: AppSpacing.screenPadding,
              children: [
                Text(l10n.chooseCenterHint),
                const SizedBox(height: AppSpacing.md),
                for (final c in data.centers)
                  AppCard(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    onTap: state.selecting ? null : () => cubit.select(c.id),
                    child: Row(
                      children: [
                        const Icon(Icons.apartment_outlined),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            c.name.isEmpty ? l10n.chooseCenterUnnamed : c.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (c.id == data.currentId)
                          Text(
                            l10n.chooseCenterCurrent,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                AddCenterButton(
                  accountType: data.accountType,
                  onReturn: cubit.load,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
