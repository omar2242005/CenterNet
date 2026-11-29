import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore_paths.dart';

/// حالة طلب التسجيل في مجموعة.
enum GroupRequestStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected'),
  cancelled('cancelled');

  const GroupRequestStatus(this.wire);
  final String wire;

  static GroupRequestStatus parse(Object? raw) {
    for (final s in GroupRequestStatus.values) {
      if (s.wire == raw) return s;
    }
    throw FormatException('حالة طلب غير معروفة: $raw');
  }
}

/// مستند `centers/{c}/groupRequests/{studentId_groupId}`.
///
/// * طلب واحد لكل (طالب، مجموعة): الـ id حتمي، فمفيش تكرار. بعد الرفض أو
///   الإلغاء أو القبول القديم، الطلب الجديد بيكتب فوق نفس المستند.
/// * [studentName] و[groupName] منسوخين للعرض في شاشة الأدمن (الـ Rules
///   بتتأكد إنهم مطابقين للأصل وقت الطلب).
/// * القبول معناه تسجيل الطالب فعلًا (student.groupIds + group.studentIds)
///   في نفس الـ Batch، والـ Rules بتتحقق من ده.
class GroupRequest {
  final String studentId;
  final String groupId;
  final String centerId;
  final String studentName;
  final String groupName;
  final String requestedBy;
  final GroupRequestStatus status;

  /// null قبل ما السيرفر يكتب الوقت (قراءة من الكاش بعد كتابة محلية).
  final DateTime? createdAt;
  final String? decidedBy;
  final DateTime? decidedAt;

  const GroupRequest({
    required this.studentId,
    required this.groupId,
    required this.centerId,
    required this.studentName,
    required this.groupName,
    required this.requestedBy,
    required this.status,
    this.createdAt,
    this.decidedBy,
    this.decidedAt,
  });

  /// id المستند: `studentId_groupId`.
  String get id => FirestoreIds.groupRequest(studentId, groupId);

  bool get isPending => status == GroupRequestStatus.pending;

  factory GroupRequest.fromMap(Map<String, dynamic> map) {
    final centerId = map['centerId'];
    final studentId = map['studentId'];
    final groupId = map['groupId'];
    final studentName = map['studentName'];
    final groupName = map['groupName'];
    final requestedBy = map['requestedBy'];
    if (centerId is! String ||
        studentId is! String ||
        groupId is! String ||
        studentName is! String ||
        groupName is! String ||
        requestedBy is! String) {
      throw const FormatException('طلب تسجيل ناقص بيانات أساسية');
    }
    return GroupRequest(
      studentId: studentId,
      groupId: groupId,
      centerId: centerId,
      studentName: studentName,
      groupName: groupName,
      requestedBy: requestedBy,
      status: GroupRequestStatus.parse(map['status']),
      createdAt: _toDate(map['createdAt']),
      decidedBy: map['decidedBy'] as String?,
      decidedAt: _toDate(map['decidedAt']),
    );
  }

  /// الـ map بتاع الطلب الجديد. [createdAt] اختياري للاختبار؛ الافتراضي
  /// serverTimestamp. المفاتيح لازم تطابق `validNewGroupRequest` في الـ Rules
  /// بالظبط (من غير decidedBy / decidedAt).
  Map<String, dynamic> toCreateMap({Object? createdAt}) {
    return <String, dynamic>{
      'centerId': centerId,
      'studentId': studentId,
      'groupId': groupId,
      'studentName': studentName,
      'groupName': groupName,
      'requestedBy': requestedBy,
      'status': GroupRequestStatus.pending.wire,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _toDate(Object? raw) =>
      raw is Timestamp ? raw.toDate() : null;
}
