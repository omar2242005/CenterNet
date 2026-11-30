import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/features/centers/models/user_centers.dart';
import 'package:center_net/features/centers/repository/my_centers_repository.dart';

class FakeMyCentersRepository implements MyCentersRepository {
  FakeMyCentersRepository({
    this.centers = const <MyCenter>[],
    this.currentId,
    this.failure,
    this.accountType,
  });

  List<MyCenter> centers;
  String? currentId;
  Failure? failure;
  String? accountType;
  final List<String> selected = <String>[];

  @override
  Future<MyCenters> load() async {
    final f = failure;
    if (f != null) throw f;
    return MyCenters(
      currentId: currentId,
      centers: centers,
      accountType: accountType,
    );
  }

  @override
  Future<void> select(String centerId) async {
    final f = failure;
    if (f != null) throw f;
    selected.add(centerId);
    currentId = centerId;
  }
}
