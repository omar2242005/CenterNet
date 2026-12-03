import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/state/view_state.dart';
import '../../groups/models/groups_roster.dart';
import '../../groups/repository/groups_repository.dart';
import '../../payments/repositories/payments_repository.dart';
import '../../students/models/students_roster.dart';
import '../../students/repository/students_repository.dart';
import '../models/admin_home_stats.dart';

/// كروت الأرقام في رئيسية الأدمن (قراءة بس، مفيش أي كتابة).
///
/// بيحمّل الطلاب والمجموعات ودفعات الشهر الحالي ويحسب [AdminHomeStats].
/// فشل التحميل بيظهر جوه قسم الأرقام بس (مع إعادة محاولة) ومش بيعطّل
/// باقي الرئيسية.
class AdminHomeStatsCubit extends Cubit<ViewState<AdminHomeStats>> {
  AdminHomeStatsCubit(
    this._students,
    this._groups,
    this._payments, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const ViewLoading<AdminHomeStats>());

  final StudentsRepository _students;
  final GroupsRepository _groups;
  final PaymentsRepository _payments;
  final DateTime Function() _now;

  Future<void> load() async {
    emit(const ViewLoading<AdminHomeStats>());
    try {
      final today = _now();
      final results = await Future.wait([
        _students.loadStudents(),
        _groups.loadGroups(),
      ]);
      final studentsRoster = results[0] as StudentsRoster;
      final groupsRoster = results[1] as GroupsRoster;
      final payments = await _payments.loadMonthPayments(
        studentsRoster.centerId,
        year: today.year,
        month: today.month,
      );
      if (isClosed) return;
      emit(
        ViewSuccess<AdminHomeStats>(
          AdminHomeStats.compute(
            year: today.year,
            month: today.month,
            students: studentsRoster.students,
            groups: groupsRoster.groups,
            monthPayments: payments,
          ),
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(ViewFailed<AdminHomeStats>(f));
    }
  }
}
