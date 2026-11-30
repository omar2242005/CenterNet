import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../models/invite_code.dart';
import '../../../core/theme/app_palette.dart';

/// بوكس عرض كود الدعوة (طالب/ولي أمر): الكود + تاريخ الانتهاء + نسخ.
Future<void> showInviteCodeDialog(BuildContext context, InviteCode invite) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        invite.kind == InviteKind.guardian
            ? l10n.linkIssueGuardianCode
            : l10n.linkIssueStudentCode,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              invite.id,
              style: Theme.of(dialogContext).textTheme.headlineMedium
                  ?.copyWith(letterSpacing: 4, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.linkIssueExpires(formatDate(l10n, invite.expiresAt)),
            style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                  color: context.palette.textSecondary,
                ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(dialogContext);
            await Clipboard.setData(ClipboardData(text: invite.id));
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.linkIssueCopied)),
            );
          },
          child: Text(l10n.linkIssueCopy),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.linkIssueClose),
        ),
      ],
    ),
  );
}
