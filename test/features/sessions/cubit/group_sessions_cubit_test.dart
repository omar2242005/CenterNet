import 'dart:async';

import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/sessions/cubit/group_sessions_cubit.dart';
import 'package:center_net/features/sessions/models/session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../helpers/fake_sessions_repository.dart';

/// تحميل "القادمة" فيها بيستنى [gate]، عشان نختبر تبديل النطاق أثناء التحميل.
class _SlowUpcomingRepository extends FakeSessionsRepository {
  _SlowUpcomingRepository({super.pastSessions});

  final Completer<List<Session>> gate = Completer<List<Session>>();

  @override
  Future<List<Session>> loadGroupSessions(Group group, {DateTime? from}) =>
      gate.future;
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  late final cairo = tz.getLocation('Africa/Cairo');

  final group = Group.fromMap('g1', <String, dynamic>{
    'centerId': 'c1',
    'name': 'مجموعة السبت',
    'teacherId': 't1',
    'createdBy': 'u1',
    'assistantIds': <String>[],
    'status': 'active',
  });

  Session sessionAt(int day) => Session.create(
    centerId: 'c1',
    groupId: 'g1',
    cairoStart: tz.TZDateTime(cairo, 2026, 12, day, 17),
    cairoEnd: tz.TZDateTime(cairo, 2026, 12, day, 18, 30),
    createdBy: 'u1',
  );

  test('الافتراضي القادمة: بيحمّل من loadGroupSessions بس', () async {
    final repo = FakeSessionsRepository(
      sessions: [sessionAt(5)],
      pastSessions: [sessionAt(1)],
    );
    final cubit = GroupSessionsCubit(repo, group);
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state.scope, SessionsScope.upcoming);
    expect(cubit.state.sessions.map((s) => s.id), [sessionAt(5).id]);
    expect(repo.calls, ['load']);
  });

  test('تبديل لـ السابقة بيحمّل الحصص الفاتتة ويستبدل القايمة', () async {
    final repo = FakeSessionsRepository(
      sessions: [sessionAt(5)],
      pastSessions: [sessionAt(2), sessionAt(1)],
    );
    final cubit = GroupSessionsCubit(repo, group);
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.setScope(SessionsScope.past);

    expect(cubit.state.scope, SessionsScope.past);
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.sessions.map((s) => s.id), [
      sessionAt(2).id,
      sessionAt(1).id,
    ]);
    expect(repo.calls, ['load', 'loadPast']);
  });

  test('اختيار نفس النطاق مش بيعيد التحميل', () async {
    final repo = FakeSessionsRepository(sessions: [sessionAt(5)]);
    final cubit = GroupSessionsCubit(repo, group);
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.setScope(SessionsScope.upcoming);

    expect(repo.calls, ['load']);
  });

  test('نتيجة تحميل قديمة بتتجاهل لو النطاق اتبدّل في النص', () async {
    final repo = _SlowUpcomingRepository(pastSessions: [sessionAt(1)]);
    final cubit = GroupSessionsCubit(repo, group);
    addTearDown(cubit.close);

    final firstLoad = cubit.load(); // القادمة: معلّقة.
    await cubit.setScope(SessionsScope.past);
    expect(cubit.state.sessions.map((s) => s.id), [sessionAt(1).id]);

    repo.gate.complete([sessionAt(5)]);
    await firstLoad;

    // القادمة المتأخرة ما تكتبش فوق السابقة.
    expect(cubit.state.scope, SessionsScope.past);
    expect(cubit.state.sessions.map((s) => s.id), [sessionAt(1).id]);
    expect(cubit.state.loading, isFalse);
  });

  test('فشل تحميل السابقة بيظهر كخطأ ويتصلّح بإعادة المحاولة', () async {
    final repo = FakeSessionsRepository(pastSessions: [sessionAt(1)])
      ..failure = const Failure.network();
    final cubit = GroupSessionsCubit(repo, group);
    addTearDown(cubit.close);

    await cubit.setScope(SessionsScope.past);
    expect(cubit.state.failure, isNotNull);
    expect(cubit.state.sessions, isEmpty);

    repo.failure = null;
    await cubit.load();

    expect(cubit.state.failure, isNull);
    expect(cubit.state.scope, SessionsScope.past);
    expect(cubit.state.sessions.map((s) => s.id), [sessionAt(1).id]);
  });
}
