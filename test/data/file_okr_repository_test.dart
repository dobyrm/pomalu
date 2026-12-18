import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pomalu/data/repositories/file_okr_repository.dart';
import 'package:pomalu/data/storage/file_okr_storage.dart';
import 'package:pomalu/domain/models/okr_node.dart';

void main() {
  test('loads empty and saves roots', () async {
    final dir = await Directory.systemTemp.createTemp('pomalu_repo_test');
    addTearDown(() => dir.delete(recursive: true));
    final storage = FileOkrStorage('${dir.path}/data.json');
    final repo = FileOkrRepository(storage);

    await repo.load();
    expect(repo.getRoots(), isEmpty);

    await repo.saveRoots(const <OkrNode>[
      OkrNode(id: 'goal-1', title: 'Goal', type: NodeType.goal),
    ]);

    final repo2 = FileOkrRepository(storage);
    await repo2.load();
    expect(repo2.getRoots().single.title, 'Goal');
  });
}
