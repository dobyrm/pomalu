import '../../domain/models/okr_node.dart';
import '../../domain/repositories/okr_repository.dart';
import '../storage/okr_storage.dart';

class FileOkrRepository implements OkrRepository {
  FileOkrRepository(this._storage);

  final OkrStorage _storage;
  List<OkrNode> _nodes = const <OkrNode>[];

  @override
  Future<void> load() async {
    final stored = await _storage.load();
    _nodes = stored ?? const <OkrNode>[];
  }

  @override
  List<OkrNode> getRoots() => List<OkrNode>.unmodifiable(_nodes);

  @override
  Future<void> saveRoots(List<OkrNode> roots) async {
    _nodes = List<OkrNode>.unmodifiable(roots);
    try {
      await _storage.save(_nodes);
    } catch (_) {
      // Keep the in-memory state usable when persistence is unavailable.
    }
  }
}
