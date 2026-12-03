import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/firestore_paths.dart';
import '../models/user_centers.dart';

/// سناتر الحساب (طالب / ولي أمر / معلم) والتبديل بينها.
abstract class MyCentersRepository {
  Future<MyCenters> load();

  /// بيخلّي [centerId] هو السنتر الحالي (لازم يكون من سناتر الحساب).
  Future<void> select(String centerId);
}

/// `users/{uid}.centerId` هو السنتر الحالي، و`centerIds` كل السناتر.
/// باقي التطبيق بيقرا `centerId` زي ما هو، فالتبديل بيشتغل من غير تغيير فيه.
class FirestoreMyCentersRepository implements MyCentersRepository {
  FirestoreMyCentersRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static const Duration timeout = Duration(seconds: 20);

  String _uid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure.permission();
    return uid;
  }

  @override
  Future<MyCenters> load() {
    return ErrorMapper.guard(() async {
      final uid = _uid();
      final userSnap = await _db
          .doc(FirestorePaths.user(uid))
          .get()
          .timeout(timeout);
      final data = userSnap.data();
      final ids = userCenterIds(data);
      final centers = await Future.wait(
        ids.map((id) async {
          var name = '';
          try {
            final snap = await _db
                .doc(FirestorePaths.center(id))
                .get()
                .timeout(timeout);
            final n = snap.data()?['name'];
            if (n is String) name = n.trim();
          } catch (_) {
            // مفيش صلاحية قراءة (عضوية معطّلة مثلًا): بنعرض من غير اسم.
          }
          return MyCenter(id: id, name: name);
        }),
      );
      final current = data?['centerId'];
      return MyCenters(
        currentId: current is String ? current : null,
        centers: centers,
        accountType: data?['accountType'] as String?,
      );
    });
  }

  @override
  Future<void> select(String centerId) {
    return ErrorMapper.guard(() async {
      final uid = _uid();
      final ref = _db.doc(FirestorePaths.user(uid));
      final data = (await ref.get().timeout(timeout)).data();
      if (!userCenterIds(data).contains(centerId)) {
        throw const Failure.validation('السنتر ده مش من سناتر حسابك.');
      }
      await ref
          .update(<String, dynamic>{
            'centerId': centerId,
            'updatedAt': FieldValue.serverTimestamp(),
          })
          .timeout(timeout);
    });
  }
}
