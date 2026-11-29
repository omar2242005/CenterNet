import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/state/view_state.dart';
import '../models/group_request.dart';
import '../repository/group_requests_repository.dart';

class GroupRequestsAdminState {
  const GroupRequestsAdminState({
    this.view = const ViewLoading<List<GroupRequest>>(),
    this.busyId,
  });

  final ViewState<List<GroupRequest>> view;

  /// id الطلب اللي عليه قبول/رفض شغال دلوقتي.
  final String? busyId;

  GroupRequestsAdminState copyWith({
    ViewState<List<GroupRequest>>? view,
    String? busyId,
    bool clearBusy = false,
  }) {
    return GroupRequestsAdminState(
      view: view ?? this.view,
      busyId: clearBusy ? null : (busyId ?? this.busyId),
    );
  }
}

/// شاشة الأدمن: الطلبات المعلّقة، قبول (تسجيل فعلي) أو رفض.
class GroupRequestsAdminCubit extends Cubit<GroupRequestsAdminState> {
  GroupRequestsAdminCubit(this._repo) : super(const GroupRequestsAdminState());

  final GroupRequestsRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(view: const ViewLoading<List<GroupRequest>>()));
    try {
      final list = await _repo.loadPending();
      if (isClosed) return;
      emit(state.copyWith(view: listViewState<GroupRequest>(list)));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(state.copyWith(view: ViewFailed<List<GroupRequest>>(f)));
    }
  }

  /// بيرجّع الخطأ أو null.
  Future<Failure?> approve(GroupRequest request) =>
      _decide(request, () => _repo.approve(request));

  Future<Failure?> reject(GroupRequest request) =>
      _decide(request, () => _repo.reject(request));

  Future<Failure?> _decide(
    GroupRequest request,
    Future<void> Function() action,
  ) async {
    if (state.busyId != null) return null;
    emit(state.copyWith(busyId: request.id));
    try {
      await action();
      if (isClosed) return null;
      final current = state.view;
      final remaining = current is ViewSuccess<List<GroupRequest>>
          ? <GroupRequest>[
              for (final r in current.data)
                if (r.id != request.id) r,
            ]
          : const <GroupRequest>[];
      emit(
        state.copyWith(
          view: listViewState<GroupRequest>(remaining),
          clearBusy: true,
        ),
      );
      return null;
    } on Failure catch (f) {
      if (!isClosed) emit(state.copyWith(clearBusy: true));
      return f;
    }
  }
}
