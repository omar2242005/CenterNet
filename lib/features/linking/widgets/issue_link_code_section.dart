import 'package:flutter/material.dart';

import '../../../app/di.dart';
import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../students/models/student.dart';
import '../repository/linking_repository.dart';
import 'invite_code_dialog.dart';

/// (أدمن) زرّين في ملف الطالب: كود ربط للطالب، وكود ربط لولي الأمر (بصلة القرابة).
class IssueLinkCodeSection extends StatefulWidget {
  const IssueLinkCodeSection({super.key, required this.student});

  final Student student;

  @override
  State<IssueLinkCodeSection> createState() => _IssueLinkCodeSectionState();
}

class _IssueLinkCodeSectionState extends State<IssueLinkCodeSection> {
  bool _busy = false;

  Future<String?> _pickRelation(AppLocalizations l10n) {
    final options = <String>[
      l10n.relationFather,
      l10n.relationMother,
      l10n.relationBrother,
      l10n.relationSister,
      l10n.relationOther,
    ];
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.linkIssueRelationTitle),
        children: [
          for (final o in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(o),
              child: Text(o),
            ),
        ],
      ),
    );
  }

  Future<void> _issue({required bool guardian}) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String? relation;
    if (guardian) {
      relation = await _pickRelation(l10n);
      if (relation == null || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      final repo = sl<LinkingRepository>();
      final invite = relation == null
          ? await repo.issueStudentCode()
          : await repo.issueGuardianCode(widget.student, relation);
      if (!mounted) return;
      setState(() => _busy = false);
      await showInviteCodeDialog(context, invite);
    } on Failure catch (f) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(f.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (widget.student.isArchived) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: l10n.linkIssueStudentCode,
          icon: Icons.qr_code_2,
          variant: AppButtonVariant.secondary,
          isLoading: _busy,
          onPressed: () => _issue(guardian: false),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.linkIssueGuardianCode,
          icon: Icons.family_restroom,
          variant: AppButtonVariant.secondary,
          isLoading: _busy,
          onPressed: () => _issue(guardian: true),
        ),
      ],
    );
  }
}
