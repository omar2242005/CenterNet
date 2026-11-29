import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/state/view_state.dart';
import '../../students/models/student.dart';
import '../models/student_link.dart';
import '../repository/linking_repository.dart';

class StudentLinksState {
  const StudentLinksState({
    this.view = const ViewLoading<List<StudentLink>>(),
    this.unlinkingId,
    this.failure,
    this.unlinkedCount = 0,
  });

  final ViewState<List<StudentLink>> view;

  /// id الربط اللي بيتفك دلوقتي (null = مفيش فك شغال).
  final String? unlinkingId;

  /// آخر فشل في فك الربط (التحميل ليه [view]).
  final Failure? failure;

  /// عدد مرات فك الربط الناجحة. الشاشة بتسمعه عشان تظهر رسالة النجاح.
  final int unlinkedCount;

  bool get busy => unlinkingId != null;
}

/// (أدمن) الحسابات المربوطة بطالب واحد + فك ربط أي حساب منها.
/// الطالب نفسه بيفضل في السنتر؛ اللي بيتغيّر هو ربط الحساب بس.
class StudentLinksCubit extends Cubit<StudentLinksState> {
  StudentLinksCubit(this._repo, this._student)
      : super(const StudentLinksState());

  final LinkingRepository _repo;
  final Student _student;

  Future<void> load() async {
    emit(const StudentLinksState());
    await _fetch(unlinkedCount: 0);
  }

  Future<void> unlink(StudentLink link) async {
    if (state.busy) return;
    final before = state.view;
    final count = state.unlinkedCount;
    emit(
      StudentLinksState(
        view: before,
        unlinkingId: link.id,
        unlinkedCount: count,
      ),
    );
    try {
      await _repo.unlink(link);
    } on Failure catch (f) {
      if (isClosed) return;
      // القايمة ممكن تكون قديمة (حد فك الربط قبلنا)، فبنحمّلها من جديد
      // ونعرض الفشل جنبها.
      await _fetch(unlinkedCount: count, failure: f, fallback: before);
      return;
    }
    if (isClosed) return;
    await _fetch(unlinkedCount: count + 1);
  }

  Future<void> _fetch({
    required int unlinkedCount,
    Failure? failure,
    ViewState<List<StudentLink>>? fallback,
  }) async {
    try {
      final items = await _repo.loadLinksForStudent(_student);
      if (isClosed) return;
      emit(
        StudentLinksState(
          view: listViewState(items),
          failure: failure,
          unlinkedCount: unlinkedCount,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      // لو التحميل فشل بعد فك الربط، بنرجّع القايمة اللي كانت معروضة
      // (لو في) وبنعرض الفشل الأحدث.
      emit(
        StudentLinksState(
          view: fallback ?? ViewFailed<List<StudentLink>>(f),
          failure: failure ?? (fallback != null ? f : null),
          unlinkedCount: unlinkedCount,
        ),
      );
    }
  }
}
