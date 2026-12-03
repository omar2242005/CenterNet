import 'package:center_net/features/centers/models/user_centers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('userCenterIds', () {
    test('مفيش مستند أو مفيش سناتر = فاضي', () {
      expect(userCenterIds(null), isEmpty);
      expect(userCenterIds(<String, dynamic>{'name': 'x'}), isEmpty);
    });

    test('حساب قديم: centerId بس', () {
      expect(userCenterIds({'centerId': 'a'}), ['a']);
    });

    test('الحالي أولًا وبعده الباقي من غير تكرار', () {
      expect(
        userCenterIds({
          'centerId': 'b',
          'centerIds': ['a', 'b', 'c', 'a'],
        }),
        ['b', 'a', 'c'],
      );
    });

    test('القيم الغريبة بتتجاهل', () {
      expect(
        userCenterIds({
          'centerId': 5,
          'centerIds': ['a', 3, '', null, 'b'],
        }),
        ['a', 'b'],
      );
      expect(userCenterIds({'centerIds': 'not-a-list'}), isEmpty);
    });
  });

  test('MyCenters.hasMany', () {
    const one = MyCenters(
      currentId: 'a',
      centers: [MyCenter(id: 'a', name: 'أ')],
    );
    const two = MyCenters(
      currentId: 'a',
      centers: [
        MyCenter(id: 'a', name: 'أ'),
        MyCenter(id: 'b', name: 'ب'),
      ],
    );
    expect(one.hasMany, isFalse);
    expect(two.hasMany, isTrue);
  });
}
