import 'package:center_net/features/auth/models/account_type.dart';
import 'package:center_net/features/home/home_route_names.dart';
import 'package:center_net/features/home/models/home_destination.dart';
import 'package:center_net/features/staff/models/staff_member.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const teacherMember = (role: StaffMemberRole.teacher, active: true);

  group('أكتر من سنتر', () {
    test('الطالب في أكتر من سنتر ولسه ما اختارش: شاشة الاختيار', () {
      expect(
        decideHome(
          accountType: AccountType.student,
          centerId: 'a',
          centerCount: 2,
          centerConfirmed: false,
        ),
        HomeDestination.chooseCenter,
      );
    });

    test('المعلم في أكتر من سنتر ولسه ما اختارش: شاشة الاختيار', () {
      expect(
        decideHome(
          accountType: AccountType.teacher,
          centerId: 'a',
          membership: teacherMember,
          centerCount: 3,
          centerConfirmed: false,
        ),
        HomeDestination.chooseCenter,
      );
    });

    test('بعد الاختيار: المعلم لرئيسيته والطالب لرئيسيته', () {
      expect(
        decideHome(
          accountType: AccountType.teacher,
          centerId: 'b',
          membership: teacherMember,
          centerCount: 2,
        ),
        HomeDestination.teacher,
      );
      expect(
        decideHome(
          accountType: AccountType.student,
          centerId: 'b',
          centerCount: 2,
        ),
        HomeDestination.student,
      );
    });

    test('سنتر واحد: مفيش اختيار', () {
      expect(
        decideHome(
          accountType: AccountType.teacher,
          centerId: 'a',
          membership: teacherMember,
          centerConfirmed: false,
        ),
        HomeDestination.teacher,
      );
    });

    test('ولي الأمر والمساعد والأدمن مبيشوفوش شاشة الاختيار', () {
      expect(
        decideHome(
          accountType: AccountType.guardian,
          centerId: 'a',
          centerCount: 2,
          centerConfirmed: false,
        ),
        HomeDestination.guardian,
      );
      expect(
        decideHome(
          accountType: AccountType.assistant,
          centerId: 'a',
          membership: (role: StaffMemberRole.assistant, active: true),
          centerCount: 2,
          centerConfirmed: false,
        ),
        HomeDestination.assistant,
      );
      expect(
        decideHome(
          accountType: AccountType.admin,
          centerId: 'a',
          membership: (role: StaffMemberRole.admin, active: true),
          centerCount: 2,
          centerConfirmed: false,
        ),
        HomeDestination.admin,
      );
    });

    test('مسار شاشة الاختيار', () {
      expect(
        HomeRoutes.forDestination(HomeDestination.chooseCenter),
        '/choose-center',
      );
    });
  });
}
