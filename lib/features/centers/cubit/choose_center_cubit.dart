import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/state/view_state.dart';
import '../models/user_centers.dart';
import '../repository/my_centers_repository.dart';

class ChooseCenterState {
  const ChooseCenterState({
    this.view = const ViewLoading<MyCenters>(),
    this.selecting = false,
    this.failure,
    this.done = false,
  });

  final ViewState<MyCenters> view;

  /// بيتبدّل لسنتر دلوقتي.
  final bool selecting;
  final Failure? failure;

  /// التبديل خلص: الشاشة ترجع للـ gate.
  final bool done;
}

class ChooseCenterCubit extends Cubit<ChooseCenterState> {
  ChooseCenterCubit(this._repo) : super(const ChooseCenterState());

  final MyCentersRepository _repo;

  Future<void> load() async {
    emit(const ChooseCenterState());
    try {
      final centers = await _repo.load();
      if (isClosed) return;
      emit(
        ChooseCenterState(
          view: centers.centers.isEmpty
              ? const ViewEmpty<MyCenters>()
              : ViewSuccess<MyCenters>(centers),
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(ChooseCenterState(view: ViewFailed<MyCenters>(f)));
    }
  }

  Future<void> select(String centerId) async {
    if (state.selecting) return;
    final before = state.view;
    emit(ChooseCenterState(view: before, selecting: true));
    try {
      await _repo.select(centerId);
      if (isClosed) return;
      emit(ChooseCenterState(view: before, done: true));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(ChooseCenterState(view: before, failure: f));
    }
  }
}
