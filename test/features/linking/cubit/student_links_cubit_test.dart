import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/state/view_state.dart';
import 'package:center_net/features/linking/cubit/student_links_cubit.dart';
import 'package:center_net/features/linking/models/student_link.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../students/helpers/fake_students_repository.dart';
import '../helpers/fake_linking_repository.dart';

void main() {
  final student = makeStudent(1, 'أحمد علي');

  List<StudentLink> idsOf(StudentLinksState s) =>
      (s.view as ViewSuccess<List<StudentLink>>).data;

  group('StudentLinksCubit', () {
    test('بيحمّل الحسابات المربوطة بالطالب', () async {
      final repo = FakeLinkingRepository(
        studentLinks: [
          makeLink('u1', kind: LinkKind.student, userName: 'أحمد'),
          makeLink('u2', relation: 'أم', userName: 'منى'),
          makeLink('u3', studentNo: 2, userName: 'تاني'), // طالب تاني
        ],
      );
      final cubit = StudentLinksCubit(repo, student);
      addTearDown(cubit.close);

      await cubit.load();

      expect(idsOf(cubit.state).map((l) => l.uid), ['u1', 'u2']);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.busy, isFalse);
    });

    test('من غير حسابات = فارغ', () async {
      final cubit = StudentLinksCubit(FakeLinkingRepository(), student);
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state.view, isA<ViewEmpty<List<StudentLink>>>());
    });

    test('فشل التحميل بيظهر كخطأ', () async {
      final repo = FakeLinkingRepository()
        ..loadLinksFailure = const Failure.network();
      final cubit = StudentLinksCubit(repo, student);
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state.view, isA<ViewFailed<List<StudentLink>>>());
    });

    test('فك الربط بيشيل الحساب ويزوّد العدّاد', () async {
      final repo = FakeLinkingRepository(
        studentLinks: [
          makeLink('u1', kind: LinkKind.student),
          makeLink('u2'),
        ],
      );
      final cubit = StudentLinksCubit(repo, student);
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.unlink(idsOf(cubit.state).last);

      expect(repo.unlinked.map((l) => l.uid), ['u2']);
      expect(idsOf(cubit.state).map((l) => l.uid), ['u1']);
      expect(cubit.state.unlinkedCount, 1);
      expect(cubit.state.busy, isFalse);
      expect(cubit.state.failure, isNull);
    });

    test('فك آخر حساب بيرجّع الحالة فارغ', () async {
      final repo = FakeLinkingRepository(studentLinks: [makeLink('u1')]);
      final cubit = StudentLinksCubit(repo, student);
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.unlink(idsOf(cubit.state).single);

      expect(cubit.state.view, isA<ViewEmpty<List<StudentLink>>>());
    });

    test('فشل فك الربط: الحساب يفضل، والفشل يظهر، والعدّاد مايزيدش', () async {
      final repo = FakeLinkingRepository(studentLinks: [makeLink('u1')])
        ..unlinkFailure = const Failure.permission();
      final cubit = StudentLinksCubit(repo, student);
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.unlink(idsOf(cubit.state).single);

      expect(cubit.state.failure, isNotNull);
      expect(idsOf(cubit.state), hasLength(1));
      expect(cubit.state.unlinkedCount, 0);
      expect(cubit.state.busy, isFalse);
      // القايمة اتحمّلت من جديد (ممكن تكون قديمة).
      expect(
        repo.calls.where((c) => c == 'loadLinksForStudent'),
        hasLength(2),
      );
    });

    test('لو التحميل فشل بعد فشل الفك، بنفضل على القايمة القديمة', () async {
      final repo = FakeLinkingRepository(studentLinks: [makeLink('u1')]);
      final cubit = StudentLinksCubit(repo, student);
      addTearDown(cubit.close);
      await cubit.load();

      repo
        ..unlinkFailure = const Failure.permission()
        ..loadLinksFailure = const Failure.network();
      await cubit.unlink(idsOf(cubit.state).single);

      expect(cubit.state.view, isA<ViewSuccess<List<StudentLink>>>());
      expect(cubit.state.failure, isNotNull);
    });

    test('retry من حالة الخطأ بيحمّل من جديد', () async {
      final repo = FakeLinkingRepository(studentLinks: [makeLink('u1')])
        ..loadLinksFailure = const Failure.network();
      final cubit = StudentLinksCubit(repo, student);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.view, isA<ViewFailed<List<StudentLink>>>());

      repo.loadLinksFailure = null;
      await cubit.load();

      expect(idsOf(cubit.state), hasLength(1));
    });
  });
}
