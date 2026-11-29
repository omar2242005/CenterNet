import 'package:center_net/app/di.dart';
import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/sessions/models/session.dart';
import 'package:center_net/features/sessions/repository/sessions_repository.dart';
import 'package:center_net/features/admin/screens/group_sessions_screen.dart';
import 'package:center_net/core/theme/app_theme.dart';
import 'package:center_net/features/groups/group_route_names.dart';
import 'package:center_net/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../helpers/pump_app.dart';
import '../helpers/fake_sessions_repository.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  late FakeSessionsRepository repo;
  late final cairo = tz.getLocation('Africa/Cairo');

  final group = Group.fromMap('g1', <String, dynamic>{
    'centerId': 'c1',
    'name': 'مجموعة السبت',
    'teacherId': 't1',
    'createdBy': 'u1',
    'assistantIds': <String>[],
    'status': 'active',
  });

  Session sessionAt(int day, {bool cancelled = false}) {
    final s = Session.create(
      centerId: 'c1',
      groupId: 'g1',
      cairoStart: tz.TZDateTime(cairo, 2026, 12, day, 17),
      cairoEnd: tz.TZDateTime(cairo, 2026, 12, day, 18, 30),
      createdBy: 'u1',
    );
    if (!cancelled) return s;
    return Session.fromMap(s.id, <String, dynamic>{
      ...s.toCreateMap(createdAt: DateTime(2026)),
      'status': 'cancelled',
    });
  }

  setUp(() {
    repo = FakeSessionsRepository(
      sessions: [sessionAt(5), sessionAt(7), sessionAt(12, cancelled: true)],
      // الحصص السابقة: الأحدث الأول.
      pastSessions: [sessionAt(1), sessionAt(2, cancelled: true)],
    );
    sl.registerSingleton<SessionsRepository>(repo);
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<void> open(WidgetTester tester) async {
    await tester.pumpApp(GroupSessionsScreen(group: group));
    await tester.pumpAndSettle();
  }

  testWidgets('بتعرض الحصص بالتاريخ والوقت والحالة', (tester) async {
    await open(tester);

    expect(find.textContaining('5 ديسمبر 2026'), findsOneWidget);
    expect(find.textContaining('7 ديسمبر 2026'), findsOneWidget);
    expect(find.text('5:00 م - 6:30 م'), findsNWidgets(3));
    expect(find.text(arL10n.sessionScheduledBadge), findsNWidgets(2));
    expect(find.text(arL10n.sessionCancelledBadge), findsOneWidget);
  });

  testWidgets('قائمة فاضية برسالة عربية', (tester) async {
    repo.sessions.clear();
    await open(tester);

    expect(find.text(arL10n.sessionsEmpty), findsOneWidget);
  });

  testWidgets('إنشاء الأسابيع الجاية بيظهر النتيجة ويعيد التحميل', (tester) async {
    repo.generateResult = (created: 6, skipped: 2);
    await open(tester);

    await tester.tap(find.text(arL10n.sessionsGenerateButton));
    await tester.pumpAndSettle();

    expect(repo.calls.where((c) => c == 'generate'), hasLength(1));
    expect(repo.calls.where((c) => c == 'load'), hasLength(2));
    expect(find.text(arL10n.sessionsGenerateResult(6, 2)), findsOneWidget);
  });

  testWidgets('إلغاء حصة بعد التأكيد بيغيّر شارتها', (tester) async {
    await open(tester);

    await tester.tap(find.byTooltip(arL10n.sessionCancelAction).first);
    await tester.pumpAndSettle();
    expect(find.text(arL10n.sessionCancelTitle), findsOneWidget);

    await tester.tap(find.text(arL10n.sessionCancelConfirm));
    await tester.pumpAndSettle();

    final cancelledId = repo.calls
        .firstWhere((c) => c.startsWith('cancel:'))
        .split(':')[1];
    expect(cancelledId, sessionAt(5).id);
    expect(find.text(arL10n.sessionCancelledBadge), findsNWidgets(2));
  });

  testWidgets('رفض نافذة الإلغاء مبيغيرش حاجة', (tester) async {
    await open(tester);

    await tester.tap(find.byTooltip(arL10n.sessionCancelAction).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(arL10n.cancel));
    await tester.pumpAndSettle();

    expect(repo.calls.where((c) => c.startsWith('cancel:')), isEmpty);
    expect(find.text(arL10n.sessionCancelledBadge), findsOneWidget);
  });

  testWidgets('الحصة الملغاة مفيهاش زر إلغاء', (tester) async {
    await open(tester);

    // 3 حصص: 2 مجدولة بزر إلغاء لكل منها، والملغاة من غير زر.
    expect(find.byTooltip(arL10n.sessionCancelAction), findsNWidgets(2));
  });

  testWidgets('زر المسح النهائي للملغاة بس', (tester) async {
    await open(tester);

    expect(find.byTooltip(arL10n.sessionDeleteAction), findsOneWidget);
  });

  testWidgets('المسح النهائي بعد التأكيد بيشيل الحصة من القائمة', (tester) async {
    await open(tester);

    await tester.tap(find.byTooltip(arL10n.sessionDeleteAction));
    await tester.pumpAndSettle();
    expect(find.text(arL10n.sessionDeleteTitle), findsOneWidget);
    await tester.tap(find.text(arL10n.sessionDeleteConfirm));
    await tester.pumpAndSettle();

    expect(repo.calls, contains('delete:${sessionAt(12).id}'));
    expect(find.text(arL10n.sessionCancelledBadge), findsNothing);
    expect(find.text(arL10n.sessionDeleted), findsOneWidget);
  });

  testWidgets('رفض نافذة المسح مبيمسحش حاجة', (tester) async {
    await open(tester);

    await tester.tap(find.byTooltip(arL10n.sessionDeleteAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(arL10n.cancel));
    await tester.pumpAndSettle();

    expect(repo.calls.where((c) => c.startsWith('delete:')), isEmpty);
    expect(find.text(arL10n.sessionCancelledBadge), findsOneWidget);
  });

  testWidgets('حصة عليها حضور: رسالة الرفض وبتفضل في القائمة', (tester) async {
    repo.deleteFailure = const Failure.validation(
      'الحصة دي عليها حضور مسجّل، مينفعش تتمسح.',
    );
    await open(tester);

    await tester.tap(find.byTooltip(arL10n.sessionDeleteAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(arL10n.sessionDeleteConfirm));
    await tester.pumpAndSettle();

    expect(find.textContaining('عليها حضور مسجّل'), findsOneWidget);
    expect(find.text(arL10n.sessionCancelledBadge), findsOneWidget);
  });

  testWidgets('فشل التحميل بيظهر مع إعادة المحاولة', (tester) async {
    repo.failure = const Failure.network();
    await open(tester);

    expect(find.text(const Failure.network().message), findsOneWidget);
    repo.failure = null;
    await tester.tap(find.text(arL10n.retry));
    await tester.pumpAndSettle();

    expect(find.textContaining('5 ديسمبر 2026'), findsOneWidget);
  });

  testWidgets('زر حضور الحصة على كل حصة (حتى الملغاة)', (tester) async {
    await open(tester);

    expect(find.byTooltip(arL10n.sessionAttendanceAction), findsNWidgets(3));
  });

  testWidgets('زر الحضور بيفتح حضور الحصة بالـ id وبيبعت الحصة', (tester) async {
    Object? receivedExtra;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => GroupSessionsScreen(group: group),
        ),
        GoRoute(
          path: GroupRoutes.sessionAttendance,
          builder: (context, state) {
            receivedExtra = state.extra;
            return Scaffold(
              body: Text('attendance:${state.pathParameters['sessionId']}'),
            );
          },
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(arL10n.sessionAttendanceAction).first);
    await tester.pumpAndSettle();

    expect(find.text('attendance:${sessionAt(5).id}'), findsOneWidget);
    expect(receivedExtra, isA<Session>());
    expect((receivedExtra! as Session).id, sessionAt(5).id);
  });

  testWidgets('السابقة: بتعرض الحصص الفاتتة وتخفي زر التوليد', (tester) async {
    await open(tester);
    expect(find.text(arL10n.sessionsGenerateButton), findsOneWidget);

    await tester.tap(find.text(arL10n.sessionsScopePast));
    await tester.pumpAndSettle();

    expect(repo.calls, contains('loadPast'));
    expect(find.textContaining('1 ديسمبر 2026'), findsOneWidget);
    expect(find.textContaining('2 ديسمبر 2026'), findsOneWidget);
    // حصص القادمة مش ظاهرة.
    expect(find.textContaining('5 ديسمبر 2026'), findsNothing);
    expect(find.text(arL10n.sessionsGenerateButton), findsNothing);
    // الحضور متاح لكل حصة سابقة.
    expect(find.byTooltip(arL10n.sessionAttendanceAction), findsNWidgets(2));
  });

  testWidgets('الرجوع للقادمة بيرجّع القايمة وزر التوليد', (tester) async {
    await open(tester);

    await tester.tap(find.text(arL10n.sessionsScopePast));
    await tester.pumpAndSettle();
    await tester.tap(find.text(arL10n.sessionsScopeUpcoming));
    await tester.pumpAndSettle();

    expect(find.textContaining('5 ديسمبر 2026'), findsOneWidget);
    expect(find.text(arL10n.sessionsGenerateButton), findsOneWidget);
  });

  testWidgets('السابقة الفاضية برسالتها هي', (tester) async {
    repo.pastSessions.clear();
    await open(tester);

    await tester.tap(find.text(arL10n.sessionsScopePast));
    await tester.pumpAndSettle();

    expect(find.text(arL10n.sessionsPastEmpty), findsOneWidget);
    expect(find.text(arL10n.sessionsEmpty), findsNothing);
  });
}
