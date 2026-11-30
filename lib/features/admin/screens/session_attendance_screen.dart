import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/cairo_time.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../attendance/screens/attendance_list_screen.dart';
import '../../sessions/models/session.dart';
import '../../../core/theme/app_palette.dart';

/// حضور أي حصة عند الأدمن (قادمة أو فاتت): نفس قايمة الحضور المشتركة
/// (بحث وفلاتر وإلغاء حضور بسبب إجباري وتحويل لطالب تاني)، في صفحة عادية
/// بزر رجوع.
///
/// [session] اختياري: لو جه من شاشة الحصص بيظهر تاريخ الحصة فوق القايمة.
/// الشاشة نفسها شغالة من [sessionId] لوحده (مثلًا لو الصفحة اتفتحت من
/// غير بيانات).
class AdminSessionAttendanceScreen extends StatelessWidget {
  const AdminSessionAttendanceScreen({
    super.key,
    required this.sessionId,
    this.session,
  });

  final String sessionId;
  final Session? session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AttendanceListScreen(
      sessionId: sessionId,
      frame: (context, body) => AppPage(
        title: l10n.sessionAttendanceTitle,
        body: Column(
          children: [
            if (session != null) _SessionHeader(session: session!),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _SessionHeader extends StatelessWidget {
  const _SessionHeader({required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final start = toCairoWallTime(session.startAt);
    final end = toCairoWallTime(session.endAt);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${l10n.weekdayName('d${start.weekday}')} '
              '${formatDate(l10n, start)} · '
              '${formatTime(l10n, start)} - ${formatTime(l10n, end)}',
              style: TextStyle(color: context.palette.textSecondary),
            ),
          ),
          if (session.isCancelled)
            StatusBadge(
              label: l10n.sessionCancelledBadge,
              tone: StatusTone.error,
            ),
        ],
      ),
    );
  }
}
