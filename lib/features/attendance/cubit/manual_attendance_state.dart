import '../../../core/state/view_state.dart';
import '../../students/models/student.dart';

/// نتيجة محاولة تسجيل حضور يدوي لطالب واحد.
enum ManualRecordResult {
  /// اتسجل في الطابور المحلي.
  recorded,

  /// عنده حضور بنفس الـ id بالفعل (مسحة أو إدخال يدوي سابق).
  alreadyRecorded,

  /// التخزين المحلي رفض أو حصل خطأ.
  failed,
}

class ManualAttendanceState {
  /// الطلاب اللي لسه ملهمش حضور في الحصة، بعد البحث.
  final ViewState<List<Student>> status;

  /// نص البحث الحالي (لتفرقة "مفيش نتايج" عن "كل الطلاب اتسجلوا").
  final String query;

  const ManualAttendanceState({
    this.status = const ViewLoading(),
    this.query = '',
  });

  ManualAttendanceState copyWith({
    ViewState<List<Student>>? status,
    String? query,
  }) => ManualAttendanceState(
    status: status ?? this.status,
    query: query ?? this.query,
  );
}
