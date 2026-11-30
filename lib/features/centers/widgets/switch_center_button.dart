import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../center_route_names.dart';
import '../models/user_centers.dart';
import '../repository/my_centers_repository.dart';

/// زرار "تبديل السنتر": بيظهر بس لو الحساب في أكتر من سنتر.
class SwitchCenterButton extends StatefulWidget {
  const SwitchCenterButton({super.key});

  @override
  State<SwitchCenterButton> createState() => _SwitchCenterButtonState();
}

class _SwitchCenterButtonState extends State<SwitchCenterButton> {
  Future<MyCenters>? _future;

  @override
  void initState() {
    super.initState();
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
        if (data == null || !data.hasMany) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: AppButton(
            label: AppLocalizations.of(context).switchCenterAction,
            variant: AppButtonVariant.secondary,
            icon: Icons.swap_horiz,
            onPressed: () => context.push(CenterRoutes.choose),
          ),
        );
      },
    );
  }
}
