import 'package:center_net/app/di.dart';
import 'package:center_net/features/linking/repository/linking_repository.dart';
import 'package:center_net/features/linking/widgets/unlink_guardian_section.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import '../helpers/fake_linking_repository.dart';

void main() {
  tearDown(() async {
    await sl.reset();
  });

  testWidgets('بيعرض صف فك ربط لكل ابن، والإلغاء من التأكيد مبيفكش', (t) async {
    final repo = FakeLinkingRepository(linked: [makeLinked(1), makeLinked(2)]);
    sl.registerSingleton<LinkingRepository>(repo);
    await t.pumpApp(const UnlinkGuardianSection());
    await t.pumpAndSettle();

    expect(find.text('طالب 1'), findsOneWidget);
    expect(find.text('طالب 2'), findsOneWidget);
    expect(find.text(arL10n.linkUnlink), findsNWidgets(2));

    await t.tap(find.text(arL10n.linkUnlink).first);
    await t.pumpAndSettle();
    expect(find.text(arL10n.linkUnlinkMessage('طالب 1')), findsOneWidget);

    await t.tap(find.text(arL10n.cancel));
    await t.pumpAndSettle();
    expect(repo.unlinked, isEmpty);
  });

  testWidgets('من غير ربط مبيظهرش حاجة', (t) async {
    sl.registerSingleton<LinkingRepository>(FakeLinkingRepository());
    await t.pumpApp(const UnlinkGuardianSection());
    await t.pumpAndSettle();

    expect(find.text(arL10n.linkUnlink), findsNothing);
  });
}
