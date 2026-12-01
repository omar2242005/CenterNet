import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/firestore_paths.dart';
import '../../payments/models/payment.dart';
import '../../attendance/cubit/manual_attendance_state.dart';
import '../../attendance/models/attendance.dart';
import '../models/pending_scan.dart';
import '../models/scan_setup.dart';
import '../rules/scan_validator.dart';
import '../services/scan_recorder.dart';

/// نوع الرد اللي بيظهر للمسّاح بعد كل مسحة.
enum ScanFeedbackKind {
  recordedPresent,
  recordedLate,
  alreadyRegistered,
  voidedBefore,
  notRegistered,
  otherCenter,
  invalidCode,
  storageError,
}

/// آخر مسحة. [seq] بيزيد مع كل رد (حتى لو نفس النوع) عشان الشاشة تحس بالتغيير.
class ScanFeedback {
  const ScanFeedback({
    required this.seq,
    required this.kind,
    this.studentId,
    this.label,
    this.paymentStatus = ScanPaymentStatus.unknown,
  });

  final int seq;
  final ScanFeedbackKind kind;
  final String? studentId;

  /// اسم للعرض بدل اسم الطالب الحقيقي. بيتحدد في وضع العرض بس (أزرار
  /// التجربة)، والمسح الحقيقي بيسبه null فبيظهر اسم الطالب من [ScanSetup].
  final String? label;

  /// [P1-خطوة4] حالة السداد لحظة المسح (بتظهر جنب نتيجة المسحة).
  final ScanPaymentStatus paymentStatus;
}

class ScanState {
  const ScanState({
    this.feedback,
    this.presentCount = 0,
    this.lateCount = 0,
    this.rejectedCount = 0,
    this.pendingCount = 0,
    this.loadFailed = false,
  });

  final ScanFeedback? feedback;
  final int presentCount;
  final int lateCount;

  /// رمز غير صالح + سنتر تاني + طالب غير مسجل.
  final int rejectedCount;
  final int pendingCount;

  /// التخزين المحلي تالف: المسح متوقف (مفيش فشل صامت).
  final bool loadFailed;

  ScanState copyWith({
    ScanFeedback? feedback,
    int? presentCount,
    int? lateCount,
    int? rejectedCount,
    int? pendingCount,
    bool? loadFailed,
  }) {
    return ScanState(
      feedback: feedback ?? this.feedback,
      presentCount: presentCount ?? this.presentCount,
      lateCount: lateCount ?? this.lateCount,
      rejectedCount: rejectedCount ?? this.rejectedCount,
      pendingCount: pendingCount ?? this.pendingCount,
      loadFailed: loadFailed ?? this.loadFailed,
    );
  }
}

/// بيربط الكاميرا بـ [ScanValidator]: كل نص QR بيتفحص، والمسحة الناجحة
/// بتتسجل في [ScanRecorder].
class ScanCubit extends Cubit<ScanState> {
  ScanCubit({
    required this.setup,
    required ScanRecorder recorder,
    DateTime Function()? clock,
    this.repeatWindow = const Duration(seconds: 3),
  }) : // الباراميتر المسمّى مينفعش يبدأ بـ _ فمينفعش initializing formal.
       // ignore: prefer_initializing_formals
       _recorder = recorder,
       _clock = clock ?? DateTime.now,
       _validator = ScanValidator(
         centerId: setup.centerId,
         sessionStart: setup.sessionStart,
         groupStudentIds: setup.groupStudentIds,
         lateAfterMinutes: setup.lateAfterMinutes,
       ),
       super(const ScanState());

  final ScanSetup setup;

  /// الكاميرا بتقرا نفس الرمز كذا مرة في الثانية؛ نفس النص جوه الفترة دي
  /// بيتتجاهل عشان المسّاح ميشوفش "مسجّل بالفعل" لرمز لسه ماسحه.
  final Duration repeatWindow;

  final ScanRecorder _recorder;
  final DateTime Function() _clock;
  final ScanValidator _validator;

  /// حالة سجل كل طالب في الجلسة دي: من السيرفر (وقت التحضير) ومن المسحات
  /// المحلية اللي على الجهاز. بتتحدّث مع كل مسحة ناجحة.
  final Map<String, ExistingAttendance> _existing =
      <String, ExistingAttendance>{};

  /// اللي اتعرض في وضع العرض بس (من غير أي تسجيل)، عشان «مسجّل بالفعل»
  /// يبان شكله من غير ما نكتب حاجة.
  final Set<String> _previewed = <String>{};
  String? _lastRaw;
  DateTime? _lastAt;
  bool _busy = false;
  int _seq = 0;

  /// بيحمّل اللي اتسجل قبل كده في الجلسة دي (لمنع التكرار): السجلات اللي
  /// كانت على السيرفر وقت التحضير + المسحات المحلية على الجهاز.
  void load() {
    try {
      _existing
        ..clear()
        ..addAll(<String, ExistingAttendance>{
          for (final sid in setup.voidedStudentIds)
            sid: ExistingAttendance.voided,
          for (final sid in setup.alreadyRecordedStudentIds)
            sid: ExistingAttendance.active,
        });
      for (final sid in _recorder.loadStudentIds(setup.sessionId)) {
        _existing[sid] = ExistingAttendance.active;
      }
      emit(state.copyWith(pendingCount: _recorder.pendingCount));
    } on FormatException {
      emit(state.copyWith(loadFailed: true));
    }
  }

  /// بتتنادى مع كل نص QR بتقراه الكاميرا.
  Future<void> onCode(String raw) async {
    if (isClosed || state.loadFailed || _busy) return;

    final now = _clock();
    final lastAt = _lastAt;
    if (raw == _lastRaw &&
        lastAt != null &&
        now.difference(lastAt) < repeatWindow) {
      return;
    }
    _lastRaw = raw;
    _lastAt = now;

    _busy = true;
    try {
      final result = _validator.validate(
        raw,
        now: now,
        existingOf: (sid) => _existing[sid] ?? ExistingAttendance.none,
      );

      if (!result.shouldWrite) {
        _emitRejectedOrDuplicate(result);
        return;
      }

      final sid = result.studentId!;
      final paymentStatus = _paymentStatusFor(sid, now);
      final added = await _recorder.record(
        PendingScan(
          id: FirestoreIds.attendance(setup.sessionId, sid),
          sessionId: setup.sessionId,
          studentId: sid,
          scannedAt: now,
          centerId: setup.centerId,
          attendanceStatus: result.timing == ScanTiming.late
              ? PendingAttendanceStatus.late
              : PendingAttendanceStatus.present,
          paymentStatus: paymentStatus,
        ),
      );
      if (isClosed) return;
      _existing[sid] = ExistingAttendance.active;

      if (!added) {
        _push(
          ScanFeedbackKind.alreadyRegistered,
          sid,
          paymentStatus: paymentStatus,
        );
        return;
      }
      final isLate = result.timing == ScanTiming.late;
      _push(
        isLate
            ? ScanFeedbackKind.recordedLate
            : ScanFeedbackKind.recordedPresent,
        sid,
        paymentStatus: paymentStatus,
        presentCount: state.presentCount + (isLate ? 0 : 1),
        lateCount: state.lateCount + (isLate ? 1 : 0),
      );
    } on Object {
      if (!isClosed) _push(ScanFeedbackKind.storageError, null);
    } finally {
      _busy = false;
    }
  }

  /// طلاب المجموعة اللي لسه ملهمش سجل في الجلسة دي (سيرفر أو محلي).
  /// الحضور اليدوي وأزرار وضع العرض بيستخدموهم.
  Iterable<String> get notRecordedStudentIds => setup.groupStudentIds.where(
    (id) =>
        (_existing[id] ?? ExistingAttendance.none) == ExistingAttendance.none,
  );

  /// تسجيل حضور يدوي بالاسم: نفس مسار المسح بالظبط (طابور محلي ثم مزامنة
  /// بـ `FirestoreScanRepository.writeAttendance`) بس بطريقة
  /// [AttendanceMethod.manual] زي شاشة الحضور اليدوي في تفاصيل الحصة.
  ///
  /// * حاضر دايمًا (زي شاشة الحضور اليدوي؛ مفيش اختيار «متأخر» هنا).
  /// * علامة السداد من [ScanSetup] لو محمّلة، وغيرها unknown.
  /// * الطالب اللي عنده سجل بالفعل بيترفض ([ManualRecordResult.alreadyRecorded])
  ///   لأن id الحضور حتمي، فالتكرار مستحيل.
  Future<ManualRecordResult> recordManual(String studentId) async {
    if (isClosed || state.loadFailed) return ManualRecordResult.failed;

    final now = _clock();
    final paymentStatus = _paymentStatusFor(studentId, now);
    final bool added;
    try {
      added = await _recorder.record(
        PendingScan(
          id: FirestoreIds.attendance(setup.sessionId, studentId),
          sessionId: setup.sessionId,
          studentId: studentId,
          scannedAt: now,
          centerId: setup.centerId,
          attendanceStatus: PendingAttendanceStatus.present,
          method: AttendanceMethod.manual,
          paymentStatus: paymentStatus,
        ),
      );
    } on Object {
      return ManualRecordResult.failed;
    }
    if (isClosed) return ManualRecordResult.failed;

    _existing[studentId] = ExistingAttendance.active;
    if (!added) {
      _push(ScanFeedbackKind.alreadyRegistered, studentId);
      return ManualRecordResult.alreadyRecorded;
    }
    _push(
      ScanFeedbackKind.recordedPresent,
      studentId,
      paymentStatus: paymentStatus,
      presentCount: state.presentCount + 1,
    );
    return ManualRecordResult.recorded;
  }

  /// وضع العرض: بيعرض شكل الرد من غير أي تسجيل — ولا كتابة على Firestore
  /// ولا مسحة في طابور المزامنة، والعدّاد المعلّق بيفضل زي ما هو.
  ///
  /// بيمشي على نفس [ScanValidator] بتاع المسح الحقيقي وبنفس بيانات الجلسة
  /// (سنتر الجلسة وطلاب المجموعة)، فاللي بيظهر هو بالظبط اللي كان هيحصل لو
  /// الرمز ده اتقرا بالكاميرا.
  ///
  /// [asRecorded] = الطالب يتعامل كأنه متسجل قبل كده (شكل «مسجّل بالفعل»).
  /// [label] = اسم للعرض بدل اسم الطالب الحقيقي.
  /// [forceTiming] = بيثبّت شكل «حاضر» أو «متأخر» مهما كان توقيت الجلسة
  /// الحقيقي: بنحرّك بس الساعة اللي بيشوفها الفاحص جوه العرض، ومنطق المسح
  /// الحقيقي وساعته ما بيتلمسواش.
  /// [paymentOverride] = بيثبّت علامة السداد في الرد بدل علامات الجلسة
  /// (العرض لازم يوري «دافع» و«مش دافع» حتى لو العلامات ما اتحمّلتش).
  void preview(
    String raw, {
    bool asRecorded = false,
    String? label,
    ScanTiming? forceTiming,
    ScanPaymentStatus? paymentOverride,
  }) {
    if (isClosed || state.loadFailed) return;

    final realNow = _clock();
    final now = switch (forceTiming) {
      ScanTiming.late => setup.sessionStart.add(
        Duration(minutes: setup.lateAfterMinutes + 1),
      ),
      ScanTiming.present => setup.sessionStart,
      null => realNow,
    };
    final parsed = FirestoreIds.tryParseQr(raw);
    if (asRecorded && parsed != null) _previewed.add(parsed.studentId);

    final result = _validator.validate(
      raw,
      now: now,
      existingOf: (sid) =>
          _existing[sid] ??
          (_previewed.contains(sid)
              ? ExistingAttendance.active
              : ExistingAttendance.none),
    );

    if (!result.shouldWrite) {
      _emitRejectedOrDuplicate(result, label: label);
      return;
    }

    // مسار النجاح مش بيضيف للـ _previewed: لو ضاف، تالت ضغطة نجاح على طالب
    // واحد في مجموعة صغيرة هتطلع «مسجّل بالفعل» بدل شكل النجاح المطلوب،
    // وأزرار العرض لازم توري شكلها كل مرة. «مسجّل بالفعل» ليه زر بيمرر
    // asRecorded صراحة.
    final sid = result.studentId!;
    final isLate = result.timing == ScanTiming.late;
    _push(
      isLate ? ScanFeedbackKind.recordedLate : ScanFeedbackKind.recordedPresent,
      sid,
      label: label,
      paymentStatus: paymentOverride ?? _paymentStatusFor(sid, realNow),
      presentCount: state.presentCount + (isLate ? 0 : 1),
      lateCount: state.lateCount + (isLate ? 1 : 0),
    );
  }

  void _emitRejectedOrDuplicate(ScanResult result, {String? label}) {
    switch (result.outcome) {
      case ScanOutcome.alreadyRegistered:
        _push(
          result.wasVoided
              ? ScanFeedbackKind.voidedBefore
              : ScanFeedbackKind.alreadyRegistered,
          result.studentId,
          label: label,
        );
      case ScanOutcome.notRegistered:
        _push(
          ScanFeedbackKind.notRegistered,
          result.studentId,
          label: label,
          rejected: true,
        );
      case ScanOutcome.otherCenter:
        _push(
          ScanFeedbackKind.otherCenter,
          result.studentId,
          label: label,
          rejected: true,
        );
      case ScanOutcome.invalidCode:
        _push(ScanFeedbackKind.invalidCode, null, rejected: true);
      case ScanOutcome.recorded:
        // مستحيل: shouldWrite بتمنع الوصول هنا.
        throw StateError('recorded مفروض يتسجل مش يترفض');
    }
  }

  /// [P1-خطوة4] حالة السداد لحظة المسح: من علامات الشهر المحمّلة في
  /// [ScanSetup]. غير معروفة لو العلامات ما اتحمّلتش (تحضير أوفلاين) أو
  /// المسح حصل في شهر تاني عن شهر العلامات.
  ScanPaymentStatus _paymentStatusFor(String studentId, DateTime now) {
    final paid = setup.paidByStudentId;
    final month = setup.paymentStatusMonth;
    if (paid == null || month == null) return ScanPaymentStatus.unknown;
    if (month != Payment.monthKey(now.year, now.month)) {
      return ScanPaymentStatus.unknown;
    }
    return paid[studentId] == true
        ? ScanPaymentStatus.paid
        : ScanPaymentStatus.unpaid;
  }

  void _push(
    ScanFeedbackKind kind,
    String? studentId, {
    String? label,
    ScanPaymentStatus paymentStatus = ScanPaymentStatus.unknown,
    int? presentCount,
    int? lateCount,
    bool rejected = false,
  }) {
    int pending;
    try {
      pending = _recorder.pendingCount;
    } on Object {
      pending = state.pendingCount;
    }
    emit(
      state.copyWith(
        feedback: ScanFeedback(
          seq: ++_seq,
          kind: kind,
          studentId: studentId,
          label: label,
          paymentStatus: paymentStatus,
        ),
        presentCount: presentCount,
        lateCount: lateCount,
        rejectedCount: state.rejectedCount + (rejected ? 1 : 0),
        pendingCount: pending,
      ),
    );
  }
}
