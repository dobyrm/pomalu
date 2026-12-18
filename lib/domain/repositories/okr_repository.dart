import '../models/okr_node.dart';

abstract class OkrRepository {
  Future<void> load();

  List<OkrNode> getRoots();

  Future<void> saveRoots(List<OkrNode> roots);
}
