import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/services/local_store.dart';
import 'package:center_net/core/services/pending_ops_guard.dart';
import 'package:center_net/core/state/view_state.dart';
import 'package:center_net/features/attendance/cubit/manual_attendance_cubit.dart';
import 'package:center_net/features/attendance/cubit/manual_attendance_state.dart';
import 'package:center_net/features/attendance/models/attendance.dart';
import 'package:center_net/features/attendance/repository/mock_attendance_repository.dart';
import 'package:center_net/features/scan/models/pending_scan.dart';
import 'package:center_net/features/scan/services/pending_scan_store.dart';
import 'package:center_net/features/sessions/models/session.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const sessionId = 'g1_20261125_1700';

  late LocalStore local;
  late PendingOpsGuard guard;
  late PendingScanStore store;

  Session session() => Session.create(
    centerId: 'c1',
    groupId: 'g1',
    cairoStart: DateTime(2026, 11, 25, 17),
    cairoEnd: DateTime(2026, 11, 25, 18),
    createdBy: 'u1',
  );

  Student student(
    String id,
    int no,
    String name, {
    StudentStatus status = StudentStatus.active,
  }) => Student.fromMap(id, {
    'centerId': 'c1',
    'studentNo': no,
    'fullName': name,
    'searchKey': name,
    'phone': '',
    'grade': '',
    'createdBy': 'u1',
    'groupIds': const ['g1'],
    'status': status.wire,
  });

  Attendance record(
    String sid, {
    AttendanceStatus status = AttendanceStatus.present,
    bool voided = false,
  }) => Attendance.fromMap('${sessionId}_$sid', {
    'centerId': 'c1',
    'sessionId': sessionId,
    'studentId': sid,
    'status': status.wire,
    'method': 'qr',
    'scannedAt': DateTime.utc(2026, 11, 25, 15, 5),
    'recordedBy': 'u1',
    'recordedAt': DateTime.utc(2026, 11, 25, 15, 5),
    'voided': voided,
    'voidedBy': voided ? 'u1' : null,
    'voidReason': voided ? 'غلطة' : null,
    'voidedAt': voided ? DateTime.utc(2026, 11, 25, 15, 10) : null,
    'paymentStatus': 'unknown',
  });

  ManualAttendanceCubit cubit({
    List<Student> students = const [],
    List<Attendance> records = const [],
  }) => ManualAttendanceCubit(
    MockAttendanceRepository(
      onCurrentCenterId: () async => 'c1',
      onSessionById: (_) async => session(),
      onGroupStudents: (_, _) async => students,
      onSessionAttendance: (_, _) async => records,
    ),
    store,
    sessionId: sessionId,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    local = await LocalStore.open();
    guard = PendingOpsGuard();
    store = PendingScanStore(local, guard);
  });

  test('بيعرض اللي لسه ملهمش حضور بس، وبيرتب بالاسم', () async {
    final c = cubit(
      students: [
        student('s1', 1, 'زياد'),
        student('s2', 2, 'أحمد'),
        student('s3', 3, 'منى'),
      ],
      records: [record('s3')],
    );
    await c.load();

    final state = c.state.status;
    expect(state, isA<ViewSuccess<List<Student>>>());
    final names = (state as ViewSuccess<List<Student>>)
        .data
        .map((s) => s.fullName)
        .toList();
    expect(names, ['أحمد', 'زياد']);
  });

  test('السجل الملغي مش بيغطي الطالب، فبيرجع في القايمة', () async {
    final c = cubit(
      students: [student('s1', 1, 'أحمد')],
      records: [record('s1', voided: true)],
    );
    await c.load();

    expect((c.state.status as ViewSuccess<List<Student>>).data, hasLength(1));
  });

  test('الغياب بعذر بيغطي الطالب', () async {
    final c = cubit(
      students: [student('s1', 1, 'أحمد')],
      records: [record('s1', status: AttendanceStatus.excused)],
    );
    await c.load();

    expect(c.state.status, isA<ViewEmpty<List<Student>>>());
  });

  test('الطالب المؤرشف مش في القايمة', () async {
    final c = cubit(
      students: [
        student('s1', 1, 'أحمد'),
        student('s2', 2, 'قديم', status: StudentStatus.archived),
      ],
    );
    await c.load();

    final ids = (c.state.status as ViewSuccess<List<Student>>)
        .data
        .map((s) => s.id);
    expect(ids, ['s1']);
  });

  test('التسجيل بيضيف مسحة يدوي في الطابور وبيشيل الطالب', () async {
    final c = cubit(students: [student('s1', 1, 'أحمد'), student('s2', 2, 'منى')]);
    await c.load();

    final result = await c.record(
      (c.state.status as ViewSuccess<List<Student>>).data.first,
    );

    expect(result, ManualRecordResult.recorded);
    final queued = store.all();
    expect(queued, hasLength(1));
    expect(queued.single.id, '${sessionId}_s1');
    expect(queued.single.studentId, 's1');
    expect(queued.single.method, AttendanceMethod.manual);
    expect(queued.single.attendanceStatus, PendingAttendanceStatus.present);
    expect(queued.single.centerId, 'c1');
    // اتشال من القايمة.
    expect(
      (c.state.status as ViewSuccess<List<Student>>).data.map((s) => s.id),
      ['s2'],
    );
    // الحارس اتحدّث: مفيش خروج وعمليات معلّقة.
    expect(guard.canLeave, isFalse);
  });

  test('نفس الطالب مرتين بيرجع alreadyRecorded', () async {
    final c = cubit(students: [student('s1', 1, 'أحمد')]);
    await c.load();
    final target = (c.state.status as ViewSuccess<List<Student>>).data.first;

    expect(await c.record(target), ManualRecordResult.recorded);
    expect(await c.record(target), ManualRecordResult.alreadyRecorded);
    expect(store.all(), hasLength(1));
  });

  test('مسحة QR قديمة بنفس الـ id بتمنع التكرار', () async {
    await store.add(
      PendingScan(
        id: '${sessionId}_s1',
        sessionId: sessionId,
        studentId: 's1',
        scannedAt: DateTime.now(),
        centerId: 'c1',
        attendanceStatus: PendingAttendanceStatus.present,
      ),
    );
    final c = cubit(students: [student('s1', 1, 'أحمد')]);
    await c.load();
    // المسحة المحلية بتغطي الطالب، فالقايمة فاضية.
    expect(c.state.status, isA<ViewEmpty<List<Student>>>());
  });

  test('البحث بالاسم أو الكود', () async {
    final c = cubit(
      students: [
        student('s1', 12, 'أحمد علي'),
        student('s2', 34, 'منى حسن'),
      ],
    );
    await c.load();

    c.search('احمد');
    expect(
      (c.state.status as ViewSuccess<List<Student>>).data.map((s) => s.id),
      ['s1'],
    );

    c.search('34');
    expect(
      (c.state.status as ViewSuccess<List<Student>>).data.map((s) => s.id),
      ['s2'],
    );

    c.search('مفيش');
    expect(c.state.status, isA<ViewEmpty<List<Student>>>());
  });

  test('فشل التحميل بيظهر كخطأ', () async {
    final c = ManualAttendanceCubit(
      MockAttendanceRepository(
        onCurrentCenterId: () async => 'c1',
        onSessionById: (_) async => throw const Failure.notFound(),
      ),
      store,
      sessionId: sessionId,
    );
    await c.load();

    expect(c.state.status, isA<ViewFailed<List<Student>>>());
  });
}
