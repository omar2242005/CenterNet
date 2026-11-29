import 'package:center_net/app/di.dart';
import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/features/linking/models/student_link.dart';
import 'package:center_net/features/linking/repository/linking_repository.dart';
import 'package:center_net/features/linking/widgets/student_links_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import '../../students/helpers/fake_students_repository.dart';
import '../helpers/fake_linking_repository.dart';

void main() {
  final student = makeStudent(1, 'أحمد علي');

  tearDown(() async {
    await sl.reset();
  });

  Future<FakeLinkingRepository> open(
    WidgetTester tester, {
    List<StudentLink>? links,
    Failure? loadFailure,
  }) async {
    // نسخة خاصة بكل اختبار: الفك بيمسح من القايمة، فمينفعش نشاركها.
    final repo = FakeLinkingRepository(
      studentLinks: links == null ? null : List<StudentLink>.of(links),
    );
    repo.loadLinksFailure = loadFailure;
    sl.registerSingleton<LinkingRepository>(repo);
    await tester.pumpApp(StudentLinksSection(student: student));
    await tester.pumpAndSettle();
    return repo;
  }

  final fullSet = <StudentLink>[
    makeLink('u1', kind: LinkKind.student, userName: 'أحمد علي'),
    makeLink(
      'u2',
      relation: 'أم',
      userName: 'منى حسن',
      userPhone: '01099998888',
    ),
    makeLink('u3'), // ربط قديم من غير اسم
  ];

  group('قسم الحسابات المربوطة', () {
    testWidgets('بيعرض الاسم والنوع والموبايل، وبديل للاسم الناقص', (t) async {
      await open(t, links: fullSet);

      expect(find.text(arL10n.linkedAccountsTitle), findsOneWidget);
      expect(find.text('أحمد علي'), findsOneWidget);
      expect(find.text(arL10n.linkedAccountStudent), findsOneWidget);
      expect(find.text('منى حسن'), findsOneWidget);
      expect(
        find.text('${arL10n.linkedAccountGuardian('أم')} · 01099998888'),
        findsOneWidget,
      );
      expect(find.text(arL10n.linkedAccountNoName), findsOneWidget);
      expect(find.byIcon(Icons.link_off), findsNWidgets(3));
    });

    testWidgets('من غير حسابات بيعرض رسالة فارغ', (t) async {
      await open(t, links: const []);

      expect(find.text(arL10n.linkedAccountsEmpty), findsOneWidget);
      expect(find.byTooltip(arL10n.linkUnlink), findsNothing);
    });

    testWidgets('الخطأ بيظهر مع إعادة المحاولة', (t) async {
      final repo = await open(
        t,
        links: fullSet,
        loadFailure: const Failure.network(),
      );
      expect(find.text(const Failure.network().message), findsOneWidget);

      repo.loadLinksFailure = null;
      await t.tap(find.text(arL10n.retry));
      await t.pumpAndSettle();

      expect(find.text('منى حسن'), findsOneWidget);
    });

    testWidgets('فك الربط بعد التأكيد: الحساب يختفي وتظهر رسالة نجاح',
        (t) async {
      final repo = await open(t, links: fullSet);

      await t.tap(find.byTooltip(arL10n.linkUnlink).at(1));
      await t.pumpAndSettle();

      // رسالة التأكيد بتسمّي الحساب والطالب.
      expect(
        find.text(arL10n.linkedAccountUnlinkMessage('منى حسن', 'أحمد علي')),
        findsOneWidget,
      );

      await t.tap(find.widgetWithText(FilledButton, arL10n.linkUnlink));
      await t.pumpAndSettle();

      expect(repo.unlinked.map((l) => l.uid), ['u2']);
      expect(find.text('منى حسن'), findsNothing);
      expect(find.text('أحمد علي'), findsOneWidget);
      expect(find.text(arL10n.linkedAccountUnlinked), findsOneWidget);
    });

    testWidgets('إلغاء التأكيد مبيفكّش حاجة', (t) async {
      final repo = await open(t, links: fullSet);

      await t.tap(find.byTooltip(arL10n.linkUnlink).first);
      await t.pumpAndSettle();
      await t.tap(find.text(arL10n.cancel));
      await t.pumpAndSettle();

      expect(repo.unlinked, isEmpty);
      expect(find.byIcon(Icons.link_off), findsNWidgets(3));
    });

    testWidgets('فشل الفك بيظهر رسالته والحساب يفضل', (t) async {
      final repo = await open(t, links: fullSet);
      repo.unlinkFailure = const Failure.validation('تعذّر فك الربط.');

      await t.tap(find.byTooltip(arL10n.linkUnlink).first);
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, arL10n.linkUnlink));
      await t.pumpAndSettle();

      expect(find.text('تعذّر فك الربط.'), findsOneWidget);
      expect(find.text(arL10n.linkedAccountUnlinked), findsNothing);
      expect(find.byIcon(Icons.link_off), findsNWidgets(3));
    });
  });
}
