import 'dart:convert';
import 'dart:io';

import '../../domain/models/okr_node.dart';
import '../dtos/okr_node_dto.dart';
import 'okr_storage.dart';

class FileOkrStorage implements OkrStorage {
  FileOkrStorage(this.filePath);

  final String filePath;

  @override
  Future<List<OkrNode>?> load() async {
    final file = File(filePath);
    if (!await file.exists()) return null;
    try {
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      final nodesRaw = decoded['nodes'];
      if (nodesRaw is! List) return null;
      return nodesRaw
          .whereType<Map<Object?, Object?>>()
          .map(
            (e) => OkrNodeDto.fromJson(
              e.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> save(List<OkrNode> nodes) async {
    final file = File(filePath);
    final dir = file.parent;
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final payload = <String, Object?>{
      'version': 1,
      'nodes': nodes.map(OkrNodeDto.toJson).toList(),
    };
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(payload));
    await tmp.rename(file.path);
  }
}
