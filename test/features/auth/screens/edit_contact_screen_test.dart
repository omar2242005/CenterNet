import 'package:center_net/app/di.dart';
import 'package:center_net/core/theme/app_theme.dart';
import 'package:center_net/l10n/app_localizations.dart';
import 'package:center_net/features/auth/models/account_type.dart';
import 'package:center_net/features/auth/models/app_user.dart';
import 'package:center_net/features/auth/repository/auth_repository.dart';
import 'package:center_net/features/auth/screens/edit_contact_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/pump_app.dart';
import '../helpers/fake_auth_repository.dart';

const _user = AppUser(
  uid: 'u1',
  name: 'اسم الحساب',
  email: 'ahmed@center.com',
  phone: '01012345678',
  accountType: AccountType.student,
  centerId: 'c1',
);

void main() {
  late FakeAuthRepository repo;

  setUp(() {
    repo = FakeAuthRepository();
    sl.registerSingleton<AuthRepository>(repo);
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<void> openScreen(WidgetTester tester) async {
    await tester.pumpApp(const EditContactScreen(user: _user));
    await tester.pumpAndSettle();
  }

  String nameField(WidgetTester tester) {
    final field = tester.widget<TextField>(find.byType(TextField).first);
    return field.controller?.text ?? '';
  }

  testWidgets('الطالب: الاسم بيتفتح من سجله مش من حسابه', (tester) async {
    repo.studentName = 'أحمد من السنتر';

    await openScreen(tester);

    expect(nameField(tester), 'أحمد من السنتر');
    expect(repo.calls, ['staffName', 'studentName']);
  });

  testWidgets('الموظف: اسم العضوية هو اللي بيظهر', (tester) async {
    repo.staffName = 'اسم العضوية';
    repo.studentName = 'اسم سجل الطالب';

    await openScreen(tester);

    expect(nameField(tester), 'اسم العضوية');
    expect(repo.calls, ['staffName']);
  });

  testWidgets('مفيش عضوية ولا سجل: اسم الحساب بيفضل زي ما هو', (tester) async {
    await openScreen(tester);

    expect(nameField(tester), 'اسم الحساب');
  });

  testWidgets('الحفظ بيبعت الاسم والموبايل وبيرجع', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: '/edit',
          builder: (_, _) => const EditContactScreen(user: _user),
        ),
      ],
    );
    addTearDown(router.dispose);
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
    router.push('/edit');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'اسم جديد');
    await tester.tap(find.text(arL10n.studentSave));
    await tester.pumpAndSettle();

    expect(repo.calls.last, 'updateContact:اسم جديد:01012345678');
    expect(find.text('home'), findsOneWidget);
  });
}
