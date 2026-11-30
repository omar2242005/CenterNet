import 'package:center_net/app/di.dart';
import 'package:center_net/features/centers/models/user_centers.dart';
import 'package:center_net/features/centers/repository/my_centers_repository.dart';
import 'package:center_net/features/centers/widgets/switch_center_button.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import '../helpers/fake_my_centers_repository.dart';

void main() {
  tearDown(() => sl.reset());

  testWidgets('بيظهر لو الحساب في أكتر من سنتر', (tester) async {
    sl.registerSingleton<MyCentersRepository>(
      FakeMyCentersRepository(
        centers: const [
          MyCenter(id: 'a', name: 'أ'),
          MyCenter(id: 'b', name: 'ب'),
        ],
        currentId: 'a',
      ),
    );
    await tester.pumpApp(const SwitchCenterButton());
    await tester.pumpAndSettle();
    expect(find.text(arL10n.switchCenterAction), findsOneWidget);
  });

  testWidgets('مبيظهرش لو سنتر واحد', (tester) async {
    sl.registerSingleton<MyCentersRepository>(
      FakeMyCentersRepository(
        centers: const [MyCenter(id: 'a', name: 'أ')],
        currentId: 'a',
      ),
    );
    await tester.pumpApp(const SwitchCenterButton());
    await tester.pumpAndSettle();
    expect(find.text(arL10n.switchCenterAction), findsNothing);
  });

  testWidgets('مبيكسرش لو الـ repository مش مسجّل', (tester) async {
    await tester.pumpApp(const SwitchCenterButton());
    await tester.pumpAndSettle();
    expect(find.text(arL10n.switchCenterAction), findsNothing);
  });
}
