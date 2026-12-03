import 'package:center_net/app/di.dart';
import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/theme/app_theme.dart';
import 'package:center_net/features/linking/repository/linking_repository.dart';
import 'package:center_net/features/students/repository/students_repository.dart';
import 'package:center_net/features/admin/screens/student_form_screen.dart';
import 'package:center_net/features/admin/screens/students_list_screen.dart';
import 'package:center_net/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/pump_app.dart';
import '../../linking/helpers/fake_linking_repository.dart';
import '../helpers/fake_students_repository.dart';

void main() {
  late FakeStudentsRepository repo;

  setUp(() {
    repo = FakeStudentsRepository(
      students: [
        makeStudent(1, 'أحمد علي'),
        makeStudent(2, 'سارة محمد'),
        makeStudent(3, 'منى حسن', archived: true),
      ],
    );
    sl.registerSingleton<StudentsRepository>(repo);
  });

  tearDown(() async {
    await sl.reset();
  });

  group('قائمة الطلاب', () {
    Future<void> openList(WidgetTester tester) async {
      await tester.pumpApp(const StudentsListScreen());
      await tester.pumpAndSettle();
    }

    testWidgets('بتعرض النشطين وتخفي المؤرشفين', (tester) async {
      await openList(tester);

      expect(find.text('أحمد علي'), findsOneWidget);
      expect(find.text('سارة محمد'), findsOneWidget);
      expect(find.text('منى حسن'), findsNothing);
    });

    testWidgets('زر كود طالب جديد بيعمل كود ويفتح بوكسه', (tester) async {
      sl.registerSingleton<LinkingRepository>(FakeLinkingRepository());
      await openList(tester);

      await tester.tap(find.byTooltip(arL10n.studentsNewCode));
      await tester.pumpAndSettle();

      expect(find.text('ABCDEFGH'), findsOneWidget);
      expect(find.text(arL10n.linkIssueStudentCode), findsWidgets);
      expect(find.text(arL10n.linkIssueCopy), findsOneWidget);
    });

    testWidgets('تبويب المستنيين بيعرض الطلاب اللي صفهم فاضي بس', (tester) async {
      repo.students.add(makeStudent(4, 'يوسف كامل', grade: ''));
      await openList(tester);

      // الافتراضي: تبويب المكمّلين، فالمستني مخفي.
      expect(find.text('يوسف كامل'), findsNothing);

      await tester.tap(find.text(arL10n.studentsTabPendingCount(1)));
      await tester.pumpAndSettle();

      expect(find.text('يوسف كامل'), findsOneWidget);
      expect(find.text('أحمد علي'), findsNothing);
      expect(find.text('سارة محمد'), findsNothing);
    });

    testWidgets('تبويب المستنيين فاضي بيعرض رسالة خاصة', (tester) async {
      await openList(tester);

      await tester.tap(find.text(arL10n.studentsTabPending));
      await tester.pumpAndSettle();

      expect(find.text(arL10n.studentsPendingEmpty), findsOneWidget);
    });

    testWidgets('زر الأرشيف بيظهر المؤرشفين', (tester) async {
      await openList(tester);

      await tester.tap(find.byTooltip(arL10n.studentsShowArchived));
      await tester.pumpAndSettle();

      expect(find.text('منى حسن'), findsOneWidget);
      expect(find.text(arL10n.studentArchivedBadge), findsOneWidget);
    });

    testWidgets('البحث بالتطبيع العربي', (tester) async {
      await openList(tester);

      await tester.enterText(find.byType(TextField), 'احمد');
      await tester.pumpAndSettle();

      expect(find.text('أحمد علي'), findsOneWidget);
      expect(find.text('سارة محمد'), findsNothing);
    });

    testWidgets('بحث من غير نتايج بيعرض رسالة', (tester) async {
      await openList(tester);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();

      expect(find.text(arL10n.studentsNoResults), findsOneWidget);
    });

    testWidgets('سنتر فاضي بيعرض رسالة فارغ', (tester) async {
      repo.students.clear();
      await openList(tester);

      expect(find.text(arL10n.studentsEmpty), findsOneWidget);
    });

    testWidgets('الخطأ بيظهر مع إعادة المحاولة', (tester) async {
      repo.loadFailure = const Failure.network();
      await openList(tester);

      expect(find.text(const Failure.network().message), findsOneWidget);

      repo.loadFailure = null;
      await tester.tap(find.text(arL10n.retry));
      await tester.pumpAndSettle();

      expect(find.text('أحمد علي'), findsOneWidget);
    });
  });

  group('نموذج الطالب', () {
    Future<void> openForm(WidgetTester tester) async {
      await tester.pumpApp(StudentFormScreen(editing: makeStudent(1, 'أحمد علي')));
      await tester.pumpAndSettle();
    }

    Future<void> tapSave(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(FilledButton, arL10n.studentSave));
      await tester.pumpAndSettle();
    }

    /// نفس الفورم لكن برواتر حقيقي، عشان نتأكد من الـ pop بعد الحفظ.
    Future<void> openFormWithRouter(
      WidgetTester tester, {
      String grade = 'الصف الأول',
    }) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(body: Text('القائمة')),
          ),
          GoRoute(
            path: '/form',
            builder: (context, state) => StudentFormScreen(
              editing: makeStudent(1, 'أحمد علي', grade: grade),
            ),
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
      router.push('/form');
      await tester.pumpAndSettle();
    }

    testWidgets('صف نص حر قديم بيتحفظ فاضي من غير خطأ', (tester) async {
      await openFormWithRouter(tester);

      // النص الحر القديم مش من القايمة، فالـ Dropdown بيعرضه "بدون تحديد".
      expect(find.text(arL10n.gradeNone), findsOneWidget);

      await tapSave(tester);

      expect(repo.calls.single, 'update:s1:أحمد علي:01012345678:');
      expect(find.text('القائمة'), findsOneWidget);
      expect(find.text(const Failure.unknown().message), findsNothing);
    });

    testWidgets('صف من القايمة بيتحفظ زي ما هو', (tester) async {
      await openFormWithRouter(tester, grade: 'الصف الثالث الثانوي');
      await tapSave(tester);

      expect(
        repo.calls.single,
        'update:s1:أحمد علي:01012345678:الصف الثالث الثانوي',
      );
    });

    testWidgets('الحقول الإجبارية فاضية = رسالة مطلوب', (tester) async {
      await openForm(tester);
      await tester.enterText(find.byType(TextFormField).at(0), '');
      await tester.enterText(find.byType(TextFormField).at(1), '');
      await tapSave(tester);

      expect(find.text(arL10n.validationRequired), findsNWidgets(2));
      expect(repo.calls, isEmpty);
    });

    testWidgets('موبايل غلط مرفوض برسالة عربية', (tester) async {
      await openForm(tester);
      await tester.enterText(find.byType(TextFormField).at(1), '123');
      await tapSave(tester);

      expect(find.text(arL10n.validationMobileInvalid), findsOneWidget);
      expect(repo.calls, isEmpty);
    });

    testWidgets('فشل الحفظ بيظهر رسالته', (tester) async {
      repo.writeFailure = const Failure.permission();
      await openForm(tester);
      await tapSave(tester);

      expect(repo.calls.single, startsWith('update:s1:أحمد علي:01012345678'));
      expect(find.text(const Failure.permission().message), findsOneWidget);
    });
  });
}
