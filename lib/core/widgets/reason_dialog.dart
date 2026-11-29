import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// نافذة سبب إجباري (إلغاء حضور، تحويل طالب...).
///
/// بترجّع النص بعد trim، أو `null` لو المستخدم قفل النافذة. زر التأكيد
/// مقفول لحد ما يكتب حاجة، فالسبب مايتخطاش بالسكوت.
Future<String?> showReasonDialog(
  BuildContext context, {
  required String title,
  required String label,
  String? hint,
  String? confirmLabel,
}) {
  final l10n = AppLocalizations.of(context);
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => _ReasonDialog(
      title: title,
      label: label,
      hint: hint,
      confirmLabel: confirmLabel ?? l10n.confirm,
      cancelLabel: l10n.cancel,
    ),
  );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.label,
    required this.confirmLabel,
    required this.cancelLabel,
    this.hint,
  });

  final String title;
  final String label;
  final String? hint;
  final String confirmLabel;
  final String cancelLabel;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reason = _controller.text.trim();
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 300,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
        ),
        onChanged: (_) => setState(() {}),
        onSubmitted: (value) {
          if (value.trim().isNotEmpty) {
            Navigator.of(context).pop(value.trim());
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          onPressed: reason.isEmpty
              ? null
              : () => Navigator.of(context).pop(reason),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
