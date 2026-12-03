/// سناتر الحساب من مستند `users/{uid}`: `centerIds` (كل السناتر) و`centerId`
/// (السنتر الحالي المختار). الحسابات القديمة عندها `centerId` بس.
///
/// الحالي أولًا، وبعده الباقي بترتيب التخزين، من غير تكرار. للتوجيه فقط،
/// الصلاحية الحقيقية من الـ Rules (members / studentLinks).
List<String> userCenterIds(Map<String, dynamic>? data) {
  if (data == null) return const <String>[];
  final out = <String>[];
  final current = data['centerId'];
  if (current is String && current.isNotEmpty) out.add(current);
  final all = data['centerIds'];
  if (all is List) {
    for (final id in all) {
      if (id is String && id.isNotEmpty && !out.contains(id)) out.add(id);
    }
  }
  return out;
}

/// سنتر واحد من سناتر الحساب (للاختيار والتبديل).
class MyCenter {
  const MyCenter({required this.id, required this.name});

  final String id;

  /// فاضي لو الاسم ما اتقراش.
  final String name;
}

/// سناتر الحساب والسنتر الحالي.
class MyCenters {
  const MyCenters({
    required this.currentId,
    required this.centers,
    this.accountType,
  });

  final String? currentId;

  /// `users.accountType` (للتوجيه فقط): بيحدد زرار "إضافة سنتر" المناسب.
  final String? accountType;
  final List<MyCenter> centers;

  bool get hasMany => centers.length > 1;
}
