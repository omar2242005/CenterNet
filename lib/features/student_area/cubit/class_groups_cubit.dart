import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/state/view_state.dart';
import '../../groups/models/group.dart';
import '../../groups/repository/groups_repository.dart';
import '../../students/models/student.dart';
import '../repository/student_data_repository.dart';

class ClassGroupsState {
  const ClassGroupsState({
    this.view = const ViewLoading<List<Group>>(),
    this.joinedIds = const <String>{},
    this.busyId,
    this.failure,
  });

  final ViewState<List<Group>> view;

  /// المجموعات اللي الطالب مسجّل فيها حاليًا.
  final Set<String> joinedIds;

  /// المجموعة اللي عليها دخول/خروج شغال دلوقتي.
  final String? busyId;

  /// آخر فشل في دخول/خروج (بيتصفّر مع العملية الجاية).
  final Failure? failure;

  ClassGroupsState copyWith({
    ViewState<List<Group>>? view,
    Set<String>? joinedIds,
    String? Function()? busyId,
    Failure? Function()? failure,
  }) => ClassGroupsState(
    view: view ?? this.view,
    joinedIds: joinedIds ?? this.joinedIds,
    busyId: busyId != null ? busyId() : this.busyId,
    failure: failure != null ? failure() : this.failure,
  );
}

/// "مجموعات صفي": المجموعات النشطة لصف الطالب، وتسجيله فيها وإلغاؤه بنفسه.
/// بيستخدم نفس `GroupsRepository.enrollStudent/unenrollStudent` بتاعة الأدمن
/// (Batch واحد للطالب والمجموعة)، والـ Rules هي اللي بتمنع الصف الغلط والسعة.
class ClassGroupsCubit extends Cubit<ClassGroupsState> {
  ClassGroupsCubit(
    this._data,
    this._groups,
    this._student, {
    this.asGuardian = false,
  }) : super(ClassGroupsState(joinedIds: _student.groupIds.toSet()));

  final StudentDataRepository _data;
  final GroupsRepository _groups;
  Student _student;

  /// حساب ولي أمر: بيتفرج بس، والقراءة بتختار الطفل الأول.
  final bool asGuardian;

  Future<void> load() async {
    emit(state.copyWith(view: const ViewLoading<List<Group>>()));
    try {
      final groups = await _data.loadClassGroups(
        _student,
        asGuardian: asGuardian,
      );
      if (isClosed) return;
      emit(state.copyWith(view: listViewState(groups)));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(state.copyWith(view: ViewFailed<List<Group>>(f)));
    }
  }

  Future<void> join(Group group) {
    if (group.isFull(group.studentIds.length)) {
      emit(
        state.copyWith(
          failure: () => const Failure.validation('المجموعة اكتملت.'),
        ),
      );
      return Future.value();
    }
    return _change(group, () => _groups.enrollStudent(group, _student), [
      ..._student.groupIds,
      group.id,
    ]);
  }

  Future<void> leave(Group group) =>
      _change(group, () => _groups.unenrollStudent(group, _student), [
        for (final id in _student.groupIds)
          if (id != group.id) id,
      ]);

  Future<void> _change(
    Group group,
    Future<void> Function() action,
    List<String> newIds,
  ) async {
    if (state.busyId != null) return;
    emit(state.copyWith(busyId: () => group.id, failure: () => null));
    try {
      await action();
      if (isClosed) return;
      _student = _student.withGroupIds(newIds);
      emit(state.copyWith(joinedIds: newIds.toSet(), busyId: () => null));
      await load(); // أعداد الأماكن المتاحة اتغيّرت
    } on Failure catch (f) {
      if (isClosed) return;
      emit(state.copyWith(busyId: () => null, failure: () => f));
    }
  }
}
