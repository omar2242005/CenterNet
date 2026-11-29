import 'package:center_net/features/group_requests/models/group_request.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> base() => <String, dynamic>{
        'centerId': 'c1',
        'studentId': 's7',
        'groupId': 'g1',
        'studentName': 'أحمد',
        'groupName': 'فيزياء',
        'requestedBy': 'u9',
        'status': 'pending',
      };

  test('الـ id هو studentId_groupId', () {
    final r = GroupRequest.fromMap(base());
    expect(r.id, 's7_g1');
    expect(r.isPending, isTrue);
  });

  test('toCreateMap بالمفاتيح اللي الـ Rules بتقبلها بالظبط', () {
    final r = GroupRequest.fromMap(base());
    final map = r.toCreateMap(createdAt: 'T');
    expect(map.keys.toSet(), {
      'centerId',
      'studentId',
      'groupId',
      'studentName',
      'groupName',
      'requestedBy',
      'status',
      'createdAt',
    });
    expect(map['status'], 'pending');
    expect(map['createdAt'], 'T');
  });

  test('قراءة طلب متقرر: التواريخ والقرار', () {
    final m = base()
      ..['status'] = 'approved'
      ..['decidedBy'] = 'adminA'
      ..['createdAt'] = Timestamp.fromDate(DateTime.utc(2026, 11, 1))
      ..['decidedAt'] = Timestamp.fromDate(DateTime.utc(2026, 11, 2));
    final r = GroupRequest.fromMap(m);
    expect(r.status, GroupRequestStatus.approved);
    expect(r.isPending, isFalse);
    expect(r.decidedBy, 'adminA');
    // Timestamp.toDate() بيرجّع وقت محلي، و DateTime.utc(...) != DateTime(...)
    // في Dart حتى لو نفس اللحظة. فنقارن بعد التحويل لـ UTC عشان الاختبار
    // ينجح في أي منطقة زمنية.
    expect(r.createdAt?.toUtc(), DateTime.utc(2026, 11, 1));
    expect(r.decidedAt?.toUtc(), DateTime.utc(2026, 11, 2));
  });

  test('مستند ناقص أو بحالة غريبة بيرمي FormatException', () {
    expect(
      () => GroupRequest.fromMap(base()..remove('studentName')),
      throwsFormatException,
    );
    expect(
      () => GroupRequest.fromMap(base()..['status'] = 'weird'),
      throwsFormatException,
    );
  });
}
