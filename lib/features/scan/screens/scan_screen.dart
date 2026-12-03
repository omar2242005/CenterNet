import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/utils/arabic_normalizer.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/scan_cubit.dart';
import '../models/scan_setup.dart';
import '../services/pending_scan_store.dart';
import '../services/scan_recorder.dart';
import '../../attendance/cubit/manual_attendance_state.dart';
import '../../attendance/models/attendance.dart';
import '../../attendance/widgets/payment_status_badge.dart';
import '../rules/scan_validator.dart';
import '../widgets/scan_camera.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/theme/app_palette.dart';

/// شاشة المسح بالكاميرا (نموذج أولي).
///
/// [setup] = null → بيانات تجريبية والمسحات في الذاكرة بس. مع [setup] حقيقي
/// المسحات بتتكتب في القائمة المحلية ([PendingScanStore]).
class ScanScreen extends StatelessWidget {
  const ScanScreen({
    super.key,
    this.setup,
    this.recorder,
    this.cameraBuilder,
    this.showDemoCases = kDebugMode,
  });

  final ScanSetup? setup;

  /// للاختبار بس. الافتراضي بيتحدد من [setup].
  final ScanRecorder? recorder;

  /// للاختبار بس. الافتراضي هو الكاميرا الحقيقية.
  final ScanCameraBuilder? cameraBuilder;

  /// أزرار وضع العرض (زر لكل شكل من أشكال الرد). ظاهرة في نسخ الـ debug بس
  /// ([kDebugMode])، فمبتوصلش للإنتاج. الضغطة بتعرض الشكل من غير أي تسجيل.
  final bool showDemoCases;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final s = setup ?? ScanSetup.demo();
        final r =
            recorder ??
            (s.isDemo
                ? MemoryScanRecorder()
                : StoreScanRecorder(sl<PendingScanStore>()));
        return ScanCubit(setup: s, recorder: r)..load();
      },
      child: _ScanView(
        cameraBuilder:
            cameraBuilder ?? (context, onCode) => ScanCamera(onCode: onCode),
        showDemoCases: showDemoCases,
      ),
    );
  }
}

class _ScanView extends StatelessWidget {
  const _ScanView({required this.cameraBuilder, required this.showDemoCases});

  final ScanCameraBuilder cameraBuilder;
  final bool showDemoCases;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ScanCubit>();

    return AppPage(
      title: l10n.scanTitle,
      body: BlocListener<ScanCubit, ScanState>(
        listenWhen: (previous, current) =>
            current.feedback != null &&
            current.feedback?.seq != previous.feedback?.seq,
        listener: (context, state) {
          // اهتزاز خفيف للنجاح، وأقوى للتنبيه أو الرفض.
          final ok = state.feedback!.kind == ScanFeedbackKind.recordedPresent;
          if (ok) {
            HapticFeedback.mediumImpact();
          } else {
            HapticFeedback.heavyImpact();
          }
        },
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: ClipRect(child: cameraBuilder(context, cubit.onCode)),
            ),
            // الرد والعدّادات مثبّتين تحت الكاميرا: أي رد لازم يبان على طول
            // من غير سكرول.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (cubit.setup.isDemo) ...[
                    Text(
                      l10n.scanDemoBanner,
                      style: TextStyle(
                        color: context.palette.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const _ResultPanel(),
                  // شرح إضافي في وضع العرض بس، ونص رسالة الخطأ نفسه
                  // ما بيتغيّرش.
                  const _DemoOtherCenterNote(),
                  const SizedBox(height: AppSpacing.sm),
                  const _Counters(),
                  const SizedBox(height: AppSpacing.sm),
                  const _ManualAttendanceButton(),
                  if (showDemoCases) ...[
                    const SizedBox(height: AppSpacing.md),
                    const _DemoCases(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// لون وأيقونة ونص الرد. النص بيوصل المعنى والشكل بيأكده (مش اللون لوحده).
({String message, Color background, Color foreground, IconData icon}) _present(
  AppLocalizations l10n,
  ScanFeedback f,
  Map<String, String> labels,
) {
  final id = f.studentId;
  // في الجلسة الحقيقية بنعرض اسم الطالب؛ في وضع العرض ممكن ييجي اسم للعرض.
  final sid = f.label ?? (id == null ? '' : (labels[id] ?? id));
  return switch (f.kind) {
    ScanFeedbackKind.recordedPresent => (
      message: l10n.scanRecordedPresent(sid),
      background: AppColors.successContainer,
      foreground: AppColors.onSuccessContainer,
      icon: Icons.check_circle_outline,
    ),
    ScanFeedbackKind.recordedLate => (
      message: l10n.scanRecordedLate(sid),
      background: AppColors.warningContainer,
      foreground: AppColors.onWarningContainer,
      icon: Icons.schedule,
    ),
    ScanFeedbackKind.alreadyRegistered => (
      message: l10n.scanAlreadyRegistered(sid),
      background: AppColors.primaryContainer,
      foreground: AppColors.onPrimaryContainer,
      icon: Icons.info_outline,
    ),
    ScanFeedbackKind.voidedBefore => (
      message: l10n.scanVoidedBefore(sid),
      background: AppColors.warningContainer,
      foreground: AppColors.onWarningContainer,
      icon: Icons.report_gmailerrorred_outlined,
    ),
    ScanFeedbackKind.notRegistered => (
      message: l10n.scanNotRegistered(sid),
      background: AppColors.warningContainer,
      foreground: AppColors.onWarningContainer,
      icon: Icons.person_off_outlined,
    ),
    ScanFeedbackKind.otherCenter => (
      message: l10n.scanOtherCenter,
      background: AppColors.errorContainer,
      foreground: AppColors.onErrorContainer,
      icon: Icons.block,
    ),
    ScanFeedbackKind.invalidCode => (
      message: l10n.scanInvalidCode,
      background: AppColors.errorContainer,
      foreground: AppColors.onErrorContainer,
      icon: Icons.qr_code_2,
    ),
    ScanFeedbackKind.storageError => (
      message: l10n.scanStorageError,
      background: AppColors.errorContainer,
      foreground: AppColors.onErrorContainer,
      icon: Icons.error_outline,
    ),
  };
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<ScanCubit>();
    final state = cubit.state;

    final ({String message, Color background, Color foreground, IconData icon})
    view;
    if (state.loadFailed) {
      view = (
        message: l10n.scanLocalListCorrupt,
        background: AppColors.errorContainer,
        foreground: AppColors.onErrorContainer,
        icon: Icons.error_outline,
      );
    } else if (state.feedback == null) {
      view = (
        message: l10n.scanWaiting,
        background: AppColors.neutralContainer,
        foreground: AppColors.onNeutralContainer,
        icon: Icons.qr_code_scanner,
      );
    } else {
      view = _present(l10n, state.feedback!, cubit.setup.studentLabels);
    }

    // علامة السداد بتظهر مع المسحات المتسجلة (مش مع الرفض أو الأخطاء).
    final kind = state.feedback?.kind;
    final showPaymentBadge =
        kind == ScanFeedbackKind.recordedPresent ||
        kind == ScanFeedbackKind.recordedLate ||
        kind == ScanFeedbackKind.alreadyRegistered;

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: view.background,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Row(
            children: [
              Icon(view.icon, color: view.foreground, size: 28),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      view.message,
                      style: TextStyle(
                        color: view.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // [P1-خطوة4] علامة السداد جنب نتيجة المسحة الناجحة.
                    if (showPaymentBadge) ...[
                      const SizedBox(height: AppSpacing.sm),
                      PaymentStatusBadge(status: state.feedback!.paymentStatus),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Counters extends StatelessWidget {
  const _Counters();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ScanCubit>().state;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        StatusBadge(
          label: l10n.scanCountPresent(state.presentCount),
          tone: StatusTone.success,
        ),
        StatusBadge(
          label: l10n.scanCountLate(state.lateCount),
          tone: StatusTone.warning,
        ),
        StatusBadge(
          label: l10n.scanCountRejected(state.rejectedCount),
          tone: StatusTone.error,
        ),
        StatusBadge(
          label: l10n.scanPendingCount(state.pendingCount),
          tone: StatusTone.info,
        ),
      ],
    );
  }
}

/// أكواد أزرار وضع العرض: سنتر مختلف عن سنتر الجلسة عشان يبان شكل «تابع
/// لسنتر آخر»، وطالب مش في المجموعة، ورمز مش بصيغة `centerId:studentId`.
const String _demoOtherCenterId = 'centerB';
const String _demoUnknownStudentId = 'zzz';
const String _demoInvalidCode = 'not-a-code';

/// أزرار وضع العرض: زر لكل شكل من أشكال الرد. بتظهر في نسخ الـ debug بس
/// ([kDebugMode])، والضغطة بتمشي على [ScanCubit.preview]: صفر كتابة على
/// Firestore وصفر مسحات في طابور المزامنة.
class _DemoCases extends StatefulWidget {
  const _DemoCases();

  @override
  State<_DemoCases> createState() => _DemoCasesState();
}

class _DemoCasesState extends State<_DemoCases> {
  /// أزرار النجاح/التأخير بتلف على الطلاب اللي لسه ملهمش سجل، فأول ضغطة
  /// واللي بعدها تفضل تعرض نجاح بدل «مسجّل بالفعل».
  int _next = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ScanCubit>();
    final centerId = cubit.setup.centerId;
    final candidates = cubit.notRecordedStudentIds.toList(growable: false);

    // لو كل طلاب الجلسة اتسجلوا فعلًا، بنستخدم أول طالب في المجموعة عشان
    // الأزرار تفضل شغالة (وساعتها النجاح هيطلع «مسجّل بالفعل»، وده سلوك حقيقي).
    String pick(int offset) {
      if (candidates.isEmpty) {
        return cubit.setup.groupStudentIds.isEmpty
            ? 's1'
            : cubit.setup.groupStudentIds.first;
      }
      return candidates[offset % candidates.length];
    }

    /// الأشكال الأربعة للتسجيل: التوقيت والسداد بيتثبتوا جوه العرض بس،
    /// عشان الشكل يطلع مضبوط حتى لو الحصة لسه في أولها أو علامات السداد
    /// ما اتحمّلتش. [n] رقم اسم العرض (طالب تجريبي n).
    void recordCase(int n, {required bool late, required bool paid}) {
      final sid = pick(_next);
      _next++;
      cubit.preview(
        '$centerId:$sid',
        label: l10n.scanDemoStudentName(n),
        forceTiming: late ? ScanTiming.late : ScanTiming.present,
        paymentOverride: paid
            ? ScanPaymentStatus.paid
            : ScanPaymentStatus.unpaid,
      );
    }

    Widget button(String label, VoidCallback onPressed) => AppButton(
      label: label,
      variant: AppButtonVariant.secondary,
      expand: false,
      onPressed: onPressed,
    );

    // صفوف بعرض ثابت (اتنين في الصف) عشان التمن أزرار يبانوا كلهم على شاشة
    // تليفون من غير سكرول.
    Widget row(List<Widget> children) => Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(child: children[i]),
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.scanDemoCasesTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.sm),
        row([
          button(
            l10n.scanDemoCasePresentPaid,
            () => recordCase(1, late: false, paid: true),
          ),
          button(
            l10n.scanDemoCasePresentUnpaid,
            () => recordCase(2, late: false, paid: false),
          ),
        ]),
        const SizedBox(height: AppSpacing.sm),
        row([
          button(
            l10n.scanDemoCaseLatePaid,
            () => recordCase(3, late: true, paid: true),
          ),
          button(
            l10n.scanDemoCaseLateUnpaid,
            () => recordCase(4, late: true, paid: false),
          ),
        ]),
        const SizedBox(height: AppSpacing.sm),
        row([
          button(
            l10n.scanDemoCaseAlready,
            () => cubit.preview(
              '$centerId:${pick(_next)}',
              asRecorded: true,
              label: l10n.scanDemoStudentName(5),
            ),
          ),
          button(
            l10n.scanDemoCaseOtherCenter,
            () => cubit.preview('$_demoOtherCenterId:${pick(_next)}'),
          ),
        ]),
        const SizedBox(height: AppSpacing.sm),
        row([
          button(
            l10n.scanDemoCaseNotRegistered,
            () => cubit.preview(
              '$centerId:$_demoUnknownStudentId',
              label: l10n.scanDemoStudentName(6),
            ),
          ),
          button(
            l10n.scanDemoCaseInvalid,
            () => cubit.preview(_demoInvalidCode),
          ),
        ]),
      ],
    );
  }
}

/// في وضع العرض بس: «تابع لسنتر آخر» معناها إن الكارت نفسه من سنتر تاني،
/// مش إن الطالب مرفوض هنا. نص رسالة الخطأ نفسه ما بيتغيّرش.
class _DemoOtherCenterNote extends StatelessWidget {
  const _DemoOtherCenterNote();

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ScanCubit>();
    if (cubit.state.feedback?.kind != ScanFeedbackKind.otherCenter) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Text(
        AppLocalizations.of(context).scanDemoOtherCenterNote,
        style: TextStyle(color: context.palette.textSecondary, fontSize: 12),
      ),
    );
  }
}

/// الحضور اليدوي من الماسح: بيفتح قايمة طلاب المجموعة اللي لسه ملهمش سجل،
/// والتسجيل حقيقي (نفس طابور المزامنة، طريقة manual) — مش وضع عرض.
class _ManualAttendanceButton extends StatelessWidget {
  const _ManualAttendanceButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ScanCubit>();
    return AppButton(
      label: l10n.manualAttendanceButton,
      icon: Icons.playlist_add_check_outlined,
      variant: AppButtonVariant.secondary,
      onPressed: cubit.state.loadFailed
          ? null
          : () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => BlocProvider<ScanCubit>.value(
                value: cubit,
                child: const _ManualAttendanceSheet(),
              ),
            ),
    );
  }
}

/// قايمة الحضور اليدوي: بحث بالاسم + دوسة على الطالب بتسجّله حضور.
class _ManualAttendanceSheet extends StatefulWidget {
  const _ManualAttendanceSheet();

  @override
  State<_ManualAttendanceSheet> createState() => _ManualAttendanceSheetState();
}

class _ManualAttendanceSheetState extends State<_ManualAttendanceSheet> {
  String _query = '';

  Future<void> _record(String studentId, String name) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final result = await context.read<ScanCubit>().recordManual(studentId);
    if (!mounted) return;
    messenger?.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          ManualRecordResult.recorded => l10n.manualAttendanceRecorded(name),
          ManualRecordResult.alreadyRecorded => l10n.manualAttendanceAlready,
          ManualRecordResult.failed => l10n.manualAttendanceFailed,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<ScanCubit>();
    final labels = cubit.setup.studentLabels;
    final query = normalizeArabic(_query.trim());

    String labelOf(String id) => labels[id] ?? id;

    final ids =
        cubit.notRecordedStudentIds
            .where(
              (id) =>
                  query.isEmpty || normalizeArabic(labelOf(id)).contains(query),
            )
            .toList()
          ..sort((a, b) => labelOf(a).compareTo(labelOf(b)));

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: Text(
                  l10n.manualAttendanceTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  l10n.manualAttendanceHint,
                  style: TextStyle(
                    color: context.palette.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SearchField(
                  onChanged: (value) => setState(() => _query = value),
                  hint: l10n.attendanceSearchHint,
                ),
              ),
              Expanded(
                child: ids.isEmpty
                    ? Center(
                        child: Text(
                          l10n.manualAttendanceEmpty,
                          style: TextStyle(
                            color: context.palette.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: AppSpacing.screenPadding,
                        itemCount: ids.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (context, index) {
                          final id = ids[index];
                          final name = labelOf(id);
                          return Row(
                            children: [
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              TextButton.icon(
                                onPressed: () => _record(id, name),
                                icon: const Icon(
                                  Icons.check_circle_outline,
                                  size: 20,
                                ),
                                label: Text(l10n.manualAttendanceRecord),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
