import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../groups/models/group.dart';
import '../../students/models/student.dart';
import '../models/group_request.dart';
import '../repository/group_requests_repository.dart';

/// حالة طلب الطالب لمجموعة معينة، زي ما بتظهر في الشاشة.
enum JoinStatus { none, pending, rejected }

class JoinGroupState {
  const JoinGroupState({
    this.groups = const <Group>[],
    this.requests = const <String, GroupRequest>{},
    this.loading = true,
    this.failure,
    this.busyGroupId,
  });

  /// المجموعات المتاحة للطلب (نشطة، من صف الطالب، مش مسجّل فيها).
  final List<Group> groups;

  /// طلبات الطالب بالـ groupId.
  final Map<String, GroupRequest> requests;
  final bool loading;
  final Failure? failure;
  final String? busyGroupId;

  JoinStatus statusOf(Group g) {
    final r = requests[g.id];
    if (r == null) return JoinStatus.none;
    return switch (r.status) {
      GroupRequestStatus.pending => JoinStatus.pending,
      GroupRequestStatus.rejected => JoinStatus.rejected,
      // ملغي أو مقبول قديم (والطالب اتشال بعدها): يقدر يطلب تاني.
      _ => JoinStatus.none,
    };
  }

  JoinGroupState copyWith({
    List<Group>? groups,
    Map<String, GroupRequest>? requests,
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
    String? busyGroupId,
    bool clearBusy = false,
  }) {
    return JoinGroupState(
      groups: groups ?? this.groups,
      requests: requests ?? this.requests,
      loading: loading ?? this.loading,
      failure: clearFailure ? null : (failure ?? this.failure),
      busyGroupId: clearBusy ? null : (busyGroupId ?? this.busyGroupId),
    );
  }
}

/// شاشة الطالب/ولي الأمر: مجموعات الصف المتاحة + طلب تسجيل/إلغاء طلب.
class JoinGroupCubit extends Cubit<JoinGroupState> {
  JoinGroupCubit(this._repo, this.student) : super(const JoinGroupState());

  final GroupRequestsRepository _repo;
  final Student student;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearFailure: true));
    try {
      final results = await Future.wait<Object>([
        _repo.loadAvailableGroups(student),
        _repo.loadForStudent(student),
      ]);
      if (isClosed) return;
      final requests = results[1] as List<GroupRequest>;
      emit(
        state.copyWith(
          groups: results[0] as List<Group>,
          requests: <String, GroupRequest>{
            for (final r in requests) r.groupId: r,
          },
          loading: false,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: f));
    }
  }

  /// بيبعت طلب. بيرجّع الخطأ أو null. بعد النجاح بيعيد تحميل الطلبات.
  Future<Failure?> request(Group group) =>
      _act(group, () => _repo.request(student, group));

  /// بيلغي الطلب المعلّق للمجموعة.
  Future<Failure?> cancel(Group group) {
    final r = state.requests[group.id];
    if (r == null) return Future<Failure?>.value(null);
    return _act(group, () => _repo.cancel(r));
  }

  Future<Failure?> _act(Group group, Future<void> Function() action) async {
    if (state.busyGroupId != null) return null;
    emit(state.copyWith(busyGroupId: group.id));
    try {
      await action();
    } on Failure catch (f) {
      if (!isClosed) emit(state.copyWith(clearBusy: true));
      return f;
    }
    // العملية نجحت. لو إعادة تحميل الطلبات فشلت منعرضش خطأ (الشاشة بتتحدّث
    // بالسحب/إعادة الفتح)، بس منسيبش العلامة مشغولة.
    try {
      final requests = await _repo.loadForStudent(student);
      if (isClosed) return null;
      emit(
        state.copyWith(
          requests: <String, GroupRequest>{
            for (final r in requests) r.groupId: r,
          },
          clearBusy: true,
        ),
      );
    } on Failure {
      if (!isClosed) emit(state.copyWith(clearBusy: true));
    }
    return null;
  }
}
