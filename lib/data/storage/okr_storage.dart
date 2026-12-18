import '../../domain/models/okr_node.dart';

abstract class OkrStorage {
  Future<List<OkrNode>?> load();

  Future<void> save(List<OkrNode> nodes);
}
