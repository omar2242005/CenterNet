import 'package:center_net/features/scan/cubit/scan_cubit.dart';
import 'package:center_net/features/attendance/cubit/manual_attendance_state.dart';
import 'package:center_net/features/attendance/models/attendance.dart';
import 'package:center_net/features/scan/models/pending_scan.dart';
import 'package:center_net/features/scan/models/scan_setup.dart';
import 'package:center_net/features/scan/rules/scan_validator.dart';
import 'package:center_net/features/scan/services/scan_recorder.dart';
import 'package:flutter_test/flutter_test.dart';

/// recorder بيرمي استثناء عند الكتابة (لاختبار فشل التخزين).
class _FailingRecorder implements ScanRecorder {
  @override
  Set<String> loadStudentIds(String sessionId) => <String>{};

  @override
  Future<bool> record(PendingScan scan) async => throw StateError('تخزين فاشل');

  @override
  int get pendingCount => 0;
}

/// recorder بيرمي FormatException عند التحميل (تخزين تالف).
class _CorruptRecorder implements ScanRecorder {
  @override
  Set<String> loadStudentIds(String sessionId) =>
      throw const FormatException('تالف');

  @override
  Future<bool> record(PendingScan scan) async => true;

  @override
  int get pendingCount => 0;
}

void main() {
  const sessionId = 'g1_20261120_1700';
  final start = DateTime.utc(2026, 11, 20, 15, 0);

  late DateTime now;
  late MemoryScanRecorder recorder;

  ScanSetup setup({
    Map<String, bool>? paidByStudentId,
    String? paymentStatusMonth,
    Set<String>? alreadyRecordedStudentIds,
    Set<String>? voidedStudentIds,
  }) => ScanSetup(
    centerId: 'c1',
    sessionId: sessionId,
    sessionStart: start,
    groupStudentIds: {'s1', 's2'},
    lateAfterMinutes: 15,
    paidByStudentId: paidByStudentId,
    paymentStatusMonth: paymentStatusMonth,
    alreadyRecordedStudentIds: alreadyRecordedStudentIds,
    voidedStudentIds: voidedStudentIds,
  );

  ScanCubit build([ScanRecorder? r, ScanSetup? s]) =>
      ScanCubit(setup: s ?? setup(), recorder: r ?? recorder, clock: () => now)
        ..load();

  setUp(() {
    now = start.add(const Duration(minutes: 5));
    recorder = MemoryScanRecorder();
  });

  test('علامة السداد: طالب مدفوع بيتسجل paid وغير المسجل unpaid', () async {
    final cubit = build(
      null,
      setup(paidByStudentId: {'s1': true}, paymentStatusMonth: '202611'),
    );
    await cubit.onCode('c1:s1');
    await cubit.onCode('c1:s2');

    expect(recorder.scans[0].paymentStatus, ScanPaymentStatus.paid);
    expect(cubit.state.feedback!.paymentStatus, ScanPaymentStatus.unpaid);
    expect(recorder.scans[1].paymentStatus, ScanPaymentStatus.unpaid);
    await cubit.close();
  });

  test('علامة السداد: من غير علامات (تحضير أوفلاين) = unknown', () async {
    final cubit = build();
    await cubit.onCode('c1:s1');

    expect(recorder.scans.single.paymentStatus, ScanPaymentStatus.unknown);
    expect(cubit.state.feedback!.paymentStatus, ScanPaymentStatus.unknown);
    await cubit.close();
  });

  test('علامة السداد: علامات شهر تاني = unknown (مش unpaid)', () async {
    final cubit = build(
      null,
      setup(paidByStudentId: {'s1': false}, paymentStatusMonth: '202610'),
    );
    await cubit.onCode('c1:s1');

    expect(recorder.scans.single.paymentStatus, ScanPaymentStatus.unknown);
    await cubit.close();
  });

  test('مسح صالح في الميعاد = حاضر وبيتسجل', () async {
    final cubit = build();
    await cubit.onCode('c1:s1');

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.recordedPresent);
    expect(cubit.state.feedback!.studentId, 's1');
    expect(cubit.state.presentCount, 1);
    expect(cubit.state.pendingCount, 1);
    expect(recorder.scans.single.id, '${sessionId}_s1');
    expect(recorder.scans.single.centerId, 'c1');
    expect(
      recorder.scans.single.attendanceStatus,
      PendingAttendanceStatus.present,
    );
    await cubit.close();
  });

  test('بعد مهلة التأخير = متأخر', () async {
    now = start.add(const Duration(minutes: 20));
    final cubit = build();
    await cubit.onCode('c1:s1');

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.recordedLate);
    expect(cubit.state.lateCount, 1);
    expect(cubit.state.presentCount, 0);
    expect(recorder.scans.single.centerId, 'c1');
    expect(
      recorder.scans.single.attendanceStatus,
      PendingAttendanceStatus.late,
    );
    await cubit.close();
  });

  test('نفس الرمز جوه فترة التكرار بيتتجاهل من غير رد جديد', () async {
    final cubit = build();
    await cubit.onCode('c1:s1');
    final seq = cubit.state.feedback!.seq;

    now = now.add(const Duration(seconds: 1));
    await cubit.onCode('c1:s1');

    expect(cubit.state.feedback!.seq, seq);
    expect(recorder.scans, hasLength(1));
    await cubit.close();
  });

  test(
    'نفس الرمز بعد فترة التكرار = مسجّل بالفعل ومن غير تسجيل تاني',
    () async {
      final cubit = build();
      await cubit.onCode('c1:s1');

      now = now.add(const Duration(seconds: 10));
      await cubit.onCode('c1:s1');

      expect(cubit.state.feedback!.kind, ScanFeedbackKind.alreadyRegistered);
      expect(cubit.state.presentCount, 1);
      expect(recorder.scans, hasLength(1));
      await cubit.close();
    },
  );

  test('طالب اتسجل قبل فتح الشاشة = مسجّل بالفعل', () async {
    final before = MemoryScanRecorder([
      PendingScan(
        id: '${sessionId}_s2',
        sessionId: sessionId,
        studentId: 's2',
        scannedAt: start,
      ),
    ]);
    final cubit = build(before);
    await cubit.onCode('c1:s2');

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.alreadyRegistered);
    expect(before.scans, hasLength(1));
    await cubit.close();
  });

  test(
    'سنتر تاني / رمز غلط / طالب برا المجموعة = مرفوض ومن غير تسجيل',
    () async {
      final cubit = build();

      await cubit.onCode('c2:s1');
      expect(cubit.state.feedback!.kind, ScanFeedbackKind.otherCenter);

      await cubit.onCode('hello');
      expect(cubit.state.feedback!.kind, ScanFeedbackKind.invalidCode);
      expect(cubit.state.feedback!.studentId, isNull);

      await cubit.onCode('c1:s9');
      expect(cubit.state.feedback!.kind, ScanFeedbackKind.notRegistered);
      expect(cubit.state.feedback!.studentId, 's9');

      expect(cubit.state.rejectedCount, 3);
      expect(recorder.scans, isEmpty);
      await cubit.close();
    },
  );

  test('المسح من الكاميرا بيتسجل بطريقة qr', () async {
    final cubit = build();
    await cubit.onCode('c1:s1');

    expect(recorder.scans.single.method, AttendanceMethod.qr);
    await cubit.close();
  });

  test('سجل موجود على السيرفر = مسجّل بالفعل من غير كتابة جديدة', () async {
    final cubit = build(null, setup(alreadyRecordedStudentIds: {'s1'}));
    await cubit.onCode('c1:s1');

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.alreadyRegistered);
    expect(recorder.scans, isEmpty);
    await cubit.close();
  });

  test('سجل ملغي على السيرفر = ملغى سابقًا', () async {
    final cubit = build(null, setup(voidedStudentIds: {'s2'}));
    await cubit.onCode('c1:s2');

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.voidedBefore);
    expect(recorder.scans, isEmpty);
    await cubit.close();
  });

  test('فشل التخزين بيظهر كخطأ ومش بيتحسب حضور', () async {
    final cubit = build(_FailingRecorder());
    await cubit.onCode('c1:s1');

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.storageError);
    expect(cubit.state.presentCount, 0);
    await cubit.close();
  });

  test('تخزين تالف بيوقف المسح بدل ما يتجاهل المشكلة', () async {
    final cubit = build(_CorruptRecorder());
    expect(cubit.state.loadFailed, isTrue);

    await cubit.onCode('c1:s1');
    expect(cubit.state.feedback, isNull);
    await cubit.close();
  });

  test('كل رد له seq أكبر من اللي قبله', () async {
    final cubit = build();
    await cubit.onCode('bad1');
    final first = cubit.state.feedback!.seq;
    await cubit.onCode('bad2');
    expect(cubit.state.feedback!.seq, greaterThan(first));
    await cubit.close();
  });
  test('وضع العرض: بيوري شكل النجاح من غير أي كتابة', () async {
    final cubit = build();
    cubit.preview('c1:s1');

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.recordedPresent);
    expect(cubit.state.presentCount, 1);
    expect(recorder.scans, isEmpty);
    expect(cubit.state.pendingCount, 0);
    await cubit.close();
  });

  test('وضع العرض: «متأخر» بيتثبت حتى لو الحصة لسه في فترة الحضور', () async {
    // now = بداية الحصة + 5 دقايق (جوه فترة الحضور، lateAfterMinutes = 15).
    final cubit = build();
    cubit.preview(
      'c1:s1',
      forceTiming: ScanTiming.late,
      paymentOverride: ScanPaymentStatus.paid,
    );

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.recordedLate);
    expect(cubit.state.feedback!.paymentStatus, ScanPaymentStatus.paid);
    expect(cubit.state.lateCount, 1);
    expect(cubit.state.presentCount, 0);
    expect(recorder.scans, isEmpty);
    expect(cubit.state.pendingCount, 0);
    await cubit.close();
  });

  test('وضع العرض: «حاضر» بيتثبت حتى بعد عدّ فترة التأخير', () async {
    now = start.add(const Duration(hours: 2));
    final cubit = build();
    cubit.preview(
      'c1:s1',
      forceTiming: ScanTiming.present,
      paymentOverride: ScanPaymentStatus.unpaid,
    );

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.recordedPresent);
    expect(cubit.state.feedback!.paymentStatus, ScanPaymentStatus.unpaid);
    expect(cubit.state.presentCount, 1);
    expect(cubit.state.lateCount, 0);
    expect(recorder.scans, isEmpty);
    await cubit.close();
  });

  test('وضع العرض: تكرار النجاح على نفس الطالب بيفضل نجاح', () async {
    // أزرار العرض لازم توري شكلها كل مرة، حتى في مجموعة صغيرة. «مسجّل
    // بالفعل» ليه زر لوحده بيمرر asRecorded.
    final cubit = build();
    cubit.preview('c1:s1', forceTiming: ScanTiming.present);
    cubit.preview('c1:s1', forceTiming: ScanTiming.present);

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.recordedPresent);
    expect(cubit.state.presentCount, 2);
    expect(recorder.scans, isEmpty);
    await cubit.close();
  });

  test('وضع العرض: «مسجّل بالفعل» من غير أي مسحة سابقة', () async {
    final cubit = build();
    cubit.preview('c1:s1', asRecorded: true);

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.alreadyRegistered);
    expect(cubit.state.presentCount, 0);
    expect(cubit.state.rejectedCount, 0);
    expect(recorder.scans, isEmpty);
    await cubit.close();
  });

  test(
    'وضع العرض: سنتر تاني وطالب برا المجموعة ورمز غلط = رفض من غير كتابة',
    () async {
      final cubit = build();
      cubit.preview('c2:s1');
      cubit.preview('c1:s9');
      cubit.preview('garbage');

      expect(cubit.state.rejectedCount, 3);
      expect(recorder.scans, isEmpty);
      expect(cubit.state.presentCount, 0);
      await cubit.close();
    },
  );

  test('وضع العرض: بيحترم السجلات اللي على السيرفر', () async {
    final cubit = build(null, setup(alreadyRecordedStudentIds: {'s1'}));
    cubit.preview('c1:s1');

    expect(cubit.state.feedback!.kind, ScanFeedbackKind.alreadyRegistered);
    expect(recorder.scans, isEmpty);
    await cubit.close();
  });

  test('وضع العرض: اسم العرض بيوصل في الرد', () async {
    final cubit = build();
    cubit.preview('c1:s1', label: 'طالب تجريبي 1');

    expect(cubit.state.feedback!.label, 'طالب تجريبي 1');
    await cubit.close();
  });

  test('الطالب المتسجل مش مرشح للحضور اليدوي ولا لزر النجاح', () async {
    final cubit = build(null, setup(alreadyRecordedStudentIds: {'s1'}));

    expect(cubit.notRecordedStudentIds, ['s2']);
    await cubit.close();
  });
  test('الحضور اليدوي: حاضر بطريقة manual مع علامة السداد', () async {
    final cubit = build(
      null,
      setup(paidByStudentId: {'s1': true}, paymentStatusMonth: '202611'),
    );

    final result = await cubit.recordManual('s1');

    expect(result, ManualRecordResult.recorded);
    final scan = recorder.scans.single;
    expect(scan.studentId, 's1');
    expect(scan.centerId, 'c1');
    expect(scan.method, AttendanceMethod.manual);
    expect(scan.attendanceStatus, PendingAttendanceStatus.present);
    expect(scan.paymentStatus, ScanPaymentStatus.paid);
    expect(cubit.state.feedback!.kind, ScanFeedbackKind.recordedPresent);
    expect(cubit.state.presentCount, 1);
    await cubit.close();
  });

  test('الحضور اليدوي: مش بيكرر نفس الطالب', () async {
    final cubit = build();

    expect(await cubit.recordManual('s1'), ManualRecordResult.recorded);
    expect(await cubit.recordManual('s1'), ManualRecordResult.alreadyRecorded);

    expect(recorder.scans, hasLength(1));
    expect(cubit.state.presentCount, 1);
    await cubit.close();
  });

  test('الحضور اليدوي: بعد التسجيل بيخرج من القايمة', () async {
    final cubit = build();
    await cubit.recordManual('s1');

    expect(cubit.notRecordedStudentIds, ['s2']);
    await cubit.close();
  });
}
