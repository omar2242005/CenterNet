import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/state/view_state.dart';
import 'package:center_net/features/group_requests/cubit/group_requests_admin_cubit.dart';
import 'package:center_net/features/group_requests/cubit/join_group_cubit.dart';
import 'package:center_net/features/group_requests/models/group_request.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_group_requests_repository.dart';

void main() {
  group('GroupRequestsAdminCubit', () {
    late FakeGroupRequestsRepository repo;

    setUp(() {
      repo = FakeGroupRequestsRepository(
        pending: [makeRequest('s1', 'g1'), makeRequest('s2', 'g1')],
      );
    });

    Future<GroupRequestsAdminCubit> loaded() async {
      final cubit = GroupRequestsAdminCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      return cubit;
    }

    test('بيحمّل الطلبات المعلّقة', () async {
      final cubit = await loaded();
      final view = cubit.state.view;
      expect(view, isA<ViewSuccess<List<GroupRequest>>>());
      expect((view as ViewSuccess<List<GroupRequest>>).data.length, 2);
    });

    test('مفيش طلبات = حالة فاضية', () async {
      repo.pending.clear();
      final cubit = await loaded();
      expect(cubit.state.view, isA<ViewEmpty<List<GroupRequest>>>());
    });

    test('فشل التحميل بيظهر كحالة خطأ', () async {
      repo.loadFailure = const Failure.network();
      final cubit = await loaded();
      expect(cubit.state.view, isA<ViewFailed<List<GroupRequest>>>());
    });

    test('القبول بيشيل الطلب من القايمة من غير إعادة تحميل', () async {
      final cubit = await loaded();
      final first = (cubit.state.view as ViewSuccess<List<GroupRequest>>)
          .data
          .first;
      final failure = await cubit.approve(first);
      expect(failure, isNull);
      expect(cubit.state.busyId, isNull);
      final left =
          (cubit.state.view as ViewSuccess<List<GroupRequest>>).data;
      expect(left.map((r) => r.id), ['s2_g1']);
      expect(repo.calls, ['loadPending', 'approve:s1_g1']);
    });

    test('رفض آخر طلب بيوصّل للحالة الفاضية', () async {
      repo.pending.removeLast();
      final cubit = await loaded();
      final only = (cubit.state.view as ViewSuccess<List<GroupRequest>>)
          .data
          .single;
      expect(await cubit.reject(only), isNull);
      expect(cubit.state.view, isA<ViewEmpty<List<GroupRequest>>>());
    });

    test('فشل القبول بيرجّع الخطأ والقايمة زي ما هي', () async {
      final cubit = await loaded();
      repo.writeFailure = const Failure.permission();
      final first = (cubit.state.view as ViewSuccess<List<GroupRequest>>)
          .data
          .first;
      expect(await cubit.approve(first), const Failure.permission());
      expect(cubit.state.busyId, isNull);
      expect(
        (cubit.state.view as ViewSuccess<List<GroupRequest>>).data.length,
        2,
      );
    });
  });

  group('JoinGroupCubit', () {
    late FakeGroupRequestsRepository repo;
    final student = makeStudent();

    setUp(() {
      repo = FakeGroupRequestsRepository(
        groups: [makeGroupIn('g1', 'فيزياء'), makeGroupIn('g2', 'كيمياء')],
        mine: [
          makeRequest('s1', 'g2', status: GroupRequestStatus.rejected),
        ],
      );
    });

    Future<JoinGroupCubit> loaded() async {
      final cubit = JoinGroupCubit(repo, student);
      addTearDown(cubit.close);
      await cubit.load();
      return cubit;
    }

    test('بيحمّل المجموعات المتاحة وحالة كل واحدة', () async {
      final cubit = await loaded();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.groups.map((g) => g.id), ['g1', 'g2']);
      expect(cubit.state.statusOf(cubit.state.groups[0]), JoinStatus.none);
      expect(
        cubit.state.statusOf(cubit.state.groups[1]),
        JoinStatus.rejected,
      );
    });

    test('طلب جديد بيبقى معلّق، وإلغاؤه بيرجّعه للحالة العادية', () async {
      final cubit = await loaded();
      final g1 = cubit.state.groups[0];
      expect(await cubit.request(g1), isNull);
      expect(cubit.state.statusOf(g1), JoinStatus.pending);
      expect(cubit.state.busyGroupId, isNull);

      expect(await cubit.cancel(g1), isNull);
      expect(cubit.state.statusOf(g1), JoinStatus.none);
    });

    test('إعادة الطلب بعد الرفض بتبقى معلّقة', () async {
      final cubit = await loaded();
      final g2 = cubit.state.groups[1];
      expect(await cubit.request(g2), isNull);
      expect(cubit.state.statusOf(g2), JoinStatus.pending);
    });

    test('فشل الطلب بيرجّع الخطأ من غير تغيير في الحالة', () async {
      final cubit = await loaded();
      final g1 = cubit.state.groups[0];
      repo.writeFailure = const Failure.permission();
      expect(await cubit.request(g1), const Failure.permission());
      expect(cubit.state.statusOf(g1), JoinStatus.none);
      expect(cubit.state.busyGroupId, isNull);
    });

    test('فشل التحميل بيظهر في الحالة', () async {
      repo.loadFailure = const Failure.network();
      final cubit = await loaded();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.failure, const Failure.network());
    });
  });
}
