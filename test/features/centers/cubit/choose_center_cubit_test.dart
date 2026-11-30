import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/state/view_state.dart';
import 'package:center_net/features/centers/cubit/choose_center_cubit.dart';
import 'package:center_net/features/centers/models/user_centers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_my_centers_repository.dart';

void main() {
  const centers = [
    MyCenter(id: 'a', name: 'النور'),
    MyCenter(id: 'b', name: 'الأمل'),
  ];

  test('load: نجاح فيه السناتر', () async {
    final repo = FakeMyCentersRepository(centers: centers, currentId: 'a');
    final cubit = ChooseCenterCubit(repo);
    await cubit.load();
    final view = cubit.state.view;
    expect(view, isA<ViewSuccess<MyCenters>>());
    expect((view as ViewSuccess<MyCenters>).data.centers, hasLength(2));
    await cubit.close();
  });

  test('load: مفيش سناتر = فارغ', () async {
    final cubit = ChooseCenterCubit(FakeMyCentersRepository());
    await cubit.load();
    expect(cubit.state.view, isA<ViewEmpty<MyCenters>>());
    await cubit.close();
  });

  test('load: فشل', () async {
    final cubit = ChooseCenterCubit(
      FakeMyCentersRepository(failure: const Failure.network()),
    );
    await cubit.load();
    expect(cubit.state.view, isA<ViewFailed<MyCenters>>());
    await cubit.close();
  });

  test('select: بيسجّل الاختيار وبيخلّص', () async {
    final repo = FakeMyCentersRepository(centers: centers, currentId: 'a');
    final cubit = ChooseCenterCubit(repo);
    await cubit.load();
    await cubit.select('b');
    expect(repo.selected, ['b']);
    expect(cubit.state.done, isTrue);
    await cubit.close();
  });

  test('select: الفشل بيظهر وميخلّصش', () async {
    final repo = FakeMyCentersRepository(centers: centers);
    final cubit = ChooseCenterCubit(repo);
    await cubit.load();
    repo.failure = const Failure.permission();
    await cubit.select('b');
    expect(cubit.state.failure, isNotNull);
    expect(cubit.state.done, isFalse);
    expect(cubit.state.selecting, isFalse);
    await cubit.close();
  });
}
