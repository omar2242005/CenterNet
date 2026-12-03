import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../center_route_names.dart';
import '../models/user_centers.dart';
import '../repository/my_centers_repository.dart';
import 'add_center_button.dart';

/// زرار "تبديل السنتر": بيظهر بس لو الحساب في أكتر من سنتر.
/// لو اتبعت [accountType] (معلم أو طالب) بيظهر معاه "إضافة سنتر بكود" دايمًا.
class SwitchCenterButton extends StatefulWidget {
  const SwitchCenterButton({super.key, this.accountType});

  /// `users.accountType` لما الزرار يتحط في حسابي. من غيره (شاشة الحساب
  /// المعطّل) مفيش زرار إضافة.
  final String? accountType;

  @override
  State<SwitchCenterButton> createState() => _SwitchCenterButtonState();
}

class _SwitchCenterButtonState extends State<SwitchCenterButton> {
  Future<MyCenters>? _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    if (sl.isRegistered<MyCentersRepository>()) {
      _future = sl<MyCentersRepository>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    if (future == null) return const SizedBox.shrink();
    return FutureBuilder<MyCenters>(
      future: future,
      builder: (context, snap) {
        final data = snap.data;
        final canAdd = addCenterRoute(widget.accountType) != null;
        final showSwitch = data != null && data.hasMany;
        if (!showSwitch && !canAdd) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showSwitch)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: AppButton(
                  label: AppLocalizations.of(context).switchCenterAction,
                  variant: AppButtonVariant.secondary,
                  icon: Icons.swap_horiz,
                  onPressed: () => context.push(CenterRoutes.choose),
                ),
              ),
            if (canAdd)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: AddCenterButton(
                  accountType: widget.accountType,
                  onReturn: () => setState(_reload),
                ),
              ),
          ],
        );
      },
    );
  }
}
