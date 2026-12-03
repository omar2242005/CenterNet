import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/search_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../scan/services/pending_scan_store.dart';
import '../../students/models/student.dart';
import '../cubit/manual_attendance_cubit.dart';
import '../cubit/manual_attendance_state.dart';
import '../repository/attendance_repository.dart';
import '../../../core/theme/app_palette.dart';

/// الحضور اليدوي: قايمة طلاب مجموعة الحصة اللي لسه ملهمش حضور، والدوسة على
/// الطالب بتسجّله. التسجيل محلي زي المسح، فشغال من غير نت وبيتزامن بعدين.
///
/// زي قايمة الحضور، الشاشة مشتركة: الدور بيبعت هيكلها من [frame].
class ManualAttendanceScreen extends StatelessWidget {
  const ManualAttendanceScreen({
    super.key,
    required this.sessionId,
    required this.frame,
  });

  final String sessionId;

  /// هيكل الشاشة (AppBar والتابات) بيجي من الدور اللي بيعرضها.
  final Widget Function(BuildContext context, Widget body) frame;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ManualAttendanceCubit(
        sl<AttendanceRepository>(),
        sl<PendingScanStore>(),
        sessionId: sessionId,
      )..load(),
      child: frame(context, const _ManualBody()),
    );
  }
}

class _ManualBody extends StatelessWidget {
  const _ManualBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ManualAttendanceCubit>();
    return BlocBuilder<ManualAttendanceCubit, ManualAttendanceState>(
      builder: (context, state) {
        final searching = state.query.trim().isNotEmpty;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                l10n.manualAttendanceHint,
                style: TextStyle(color: context.palette.textSecondary),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: SearchField(
                onChanged: cubit.search,
                hint: l10n.attendanceSearchHint,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: AsyncView<List<Student>>(
                state: state.status,
                onRetry: cubit.load,
                emptyMessage: searching
                    ? l10n.attendanceNoResults
                    : l10n.manualAttendanceEmpty,
                emptyIcon: searching ? Icons.search_off : Icons.done_all,
                builder: (context, students) => _StudentsList(
                  students: students,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StudentsList extends StatelessWidget {
  const _StudentsList({required this.students});

  final List<Student> students;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: AppSpacing.screenPadding,
      itemCount: students.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => _StudentRow(student: students[index]),
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.student});

  final Student student;

  Future<void> _record(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final result = await context.read<ManualAttendanceCubit>().record(student);
    if (!context.mounted) return;

    final message = switch (result) {
      ManualRecordResult.recorded => l10n.manualAttendanceRecorded(
        student.fullName,
      ),
      ManualRecordResult.alreadyRecorded => l10n.manualAttendanceAlready,
      ManualRecordResult.failed => l10n.manualAttendanceFailed,
    };
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.attendanceStudentCode(student.studentNo),
                  style: TextStyle(color: context.palette.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TextButton.icon(
            onPressed: () => _record(context),
            icon: const Icon(Icons.check_circle_outline),
            label: Text(l10n.manualAttendanceRecord),
          ),
        ],
      ),
    );
  }
}
