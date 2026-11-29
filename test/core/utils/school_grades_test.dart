import 'package:center_net/core/utils/school_grades.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('12 صف: 6 ابتدائي و3 إعدادي و3 ثانوي، من غير تكرار', () {
    expect(SchoolGrades.all, hasLength(12));
    expect(SchoolGrades.all.toSet(), hasLength(12));
    expect(SchoolGrades.all.where((g) => g.endsWith('الابتدائي')), hasLength(6));
    expect(SchoolGrades.all.where((g) => g.endsWith('الإعدادي')), hasLength(3));
    expect(SchoolGrades.all.where((g) => g.endsWith('الثانوي')), hasLength(3));
  });

  test('كل صف أقصر من حد الـ Rules (60)', () {
    for (final g in SchoolGrades.all) {
      expect(g.length, lessThanOrEqualTo(60));
    }
  });

  test('isValid / isValidOrEmpty بيقارنوا بالنص زي ما هو', () {
    expect(SchoolGrades.isValid('الصف الثالث الثانوي'), isTrue);
    expect(SchoolGrades.isValid(''), isFalse);
    expect(SchoolGrades.isValid('تالتة ثانوي'), isFalse);
    expect(SchoolGrades.isValid(' الصف الثالث الثانوي'), isFalse);
    expect(SchoolGrades.isValidOrEmpty(''), isTrue);
    expect(SchoolGrades.isValidOrEmpty('الصف الأول الابتدائي'), isTrue);
    expect(SchoolGrades.isValidOrEmpty('x'), isFalse);
  });

  test('selectable: القيمة لو سليمة، وإلا null', () {
    expect(SchoolGrades.selectable('الصف الأول الإعدادي'), 'الصف الأول الإعدادي');
    expect(SchoolGrades.selectable('٣ ثانوي'), isNull);
    expect(SchoolGrades.selectable(''), isNull);
  });
}
