import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/state/view_state.dart';
import '../../groups/models/group.dart';
import '../models/session.dart';
import '../repository/sessions_repository.dart';

/// أي حصص معروضة: القادمة (من النهارده) ولا السابقة (اللي فاتت).
enum SessionsScope { upcoming, past }

class GroupSessionsState {
  const GroupSessionsState({
    this.scope = SessionsScope.upcoming,
    this.sessions = const <Session>[],
    this.loading = true,
    this.failure,
    this.generating = false,
    this.cancellingId,
    this.deletingId,
  });

  final SessionsScope scope;
  final List<Session> sessions;
  final bool loading;
  final Failure? failure;

  /// توليد "الأسابيع الجاية" شغال دلوقتي.
  final bool generating;

  /// الحصة اللي عليها إلغاء شغال دلوقتي (إلغاء واحد في المرة).
  final String? cancellingId;

  /// الحصة اللي عليها مسح نهائي شغال دلوقتي.
  final String? deletingId;

  GroupSessionsState copyWith({
    SessionsScope? scope,
    List<Session>? sessions,
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
    bool? generating,
    String? cancellingId,
    bool clearCancelling = false,
    String? deletingId,
    bool clearDeleting = false,
  }) {
    return GroupSessionsState(
      scope: scope ?? this.scope,
      sessions: sessions ?? this.sessions,
      loading: loading ?? this.loading,
      failure: clearFailure ? null : (failure ?? this.failure),
      generating: generating ?? this.generating,
      cancellingId: clearCancelling ? null : (cancellingId ?? this.cancellingId),
      deletingId: clearDeleting ? null : (deletingId ?? this.deletingId),
    );
  }

  /// تحميل · فارغ · خطأ · نجاح.
  ViewState<List<Session>> get view {
    if (loading) return const ViewLoading<List<Session>>();
    final f = failure;
    if (f != null) return ViewFailed<List<Session>>(f);
    return listViewState<Session>(sessions);
  }
}

/// حصص مجموعة واحدة: عرض القادمة (من النهارده) أو السابقة، توليد الأسابيع
/// الجاية، إلغاء.
class GroupSessionsCubit extends Cubit<GroupSessionsState> {
  GroupSessionsCubit(this._repo, this.group)
      : super(const GroupSessionsState());

  final SessionsRepository _repo;
  final Group group;

  /// رقم آخر طلب تحميل: لو المستخدم بدّل بين "القادمة" و"السابقة" والتحميل
  /// الأول لسه شغال، نتيجته القديمة بتتجاهل.
  int _loadToken = 0;

  Future<void> load() async {
    final token = ++_loadToken;
    final scope = state.scope;
    emit(state.copyWith(loading: true, clearFailure: true));
    try {
      final sessions = await _fetch(scope);
      if (isClosed || token != _loadToken) return;
      emit(state.copyWith(sessions: sessions, loading: false));
    } on Failure catch (f) {
      if (isClosed || token != _loadToken) return;
      emit(state.copyWith(loading: false, failure: f));
    }
  }

  /// تبديل بين القادمة والسابقة وإعادة التحميل.
  Future<void> setScope(SessionsScope scope) async {
    if (scope == state.scope) return;
    emit(state.copyWith(scope: scope, sessions: const <Session>[]));
    await load();
  }

  Future<List<Session>> _fetch(SessionsScope scope) => switch (scope) {
    SessionsScope.upcoming => _repo.loadGroupSessions(group),
    SessionsScope.past => _repo.loadPastGroupSessions(group),
  };

  /// بيولّد حصص الأسابيع الجاية ويعيد تحميل القائمة.
  /// بيرجّع نتيجة التوليد عند النجاح، أو الخطأ عند الفشل (للـ SnackBar).
  Future<({GenerateResult? result, Failure? failure})> generate() async {
    if (state.generating) return (result: null, failure: null);
    emit(state.copyWith(generating: true));
    try {
      final result = await _repo.generateUpcoming(group);
      final sessions = await _repo.loadGroupSessions(group);
      if (isClosed) return (result: result, failure: null);
      // لو المستخدم راح لـ "السابقة" أثناء التوليد، قايمتها ما تتبدلش.
      emit(
        state.scope == SessionsScope.upcoming
            ? state.copyWith(sessions: sessions, generating: false)
            : state.copyWith(generating: false),
      );
      return (result: result, failure: null);
    } on Failure catch (f) {
      if (!isClosed) emit(state.copyWith(generating: false));
      return (result: null, failure: f);
    }
  }

  /// بيلغي الحصة ويحدّثها في القائمة. بيرجّع الخطأ (للـ SnackBar) أو null.
  Future<Failure?> cancel(Session session) async {
    if (state.cancellingId != null) return null;
    emit(state.copyWith(cancellingId: session.id));
    try {
      final updated = await _repo.cancelSession(session);
      if (isClosed) return null;
      emit(
        state.copyWith(
          sessions: [
            for (final s in state.sessions)
              if (s.id == updated.id) updated else s,
          ],
          clearCancelling: true,
        ),
      );
      return null;
    } on Failure catch (f) {
      if (!isClosed) emit(state.copyWith(clearCancelling: true));
      return f;
    }
  }

  /// بيمسح حصة ملغاة نهائيًا ويشيلها من القائمة. بيرجّع الخطأ أو null.
  Future<Failure?> deleteCancelled(Session session) async {
    if (state.deletingId != null || state.cancellingId != null) return null;
    emit(state.copyWith(deletingId: session.id));
    try {
      await _repo.deleteCancelledSession(session);
      if (isClosed) return null;
      emit(
        state.copyWith(
          sessions: [
            for (final s in state.sessions)
              if (s.id != session.id) s,
          ],
          clearDeleting: true,
        ),
      );
      return null;
    } on Failure catch (f) {
      if (!isClosed) emit(state.copyWith(clearDeleting: true));
      return f;
    }
  }
}
