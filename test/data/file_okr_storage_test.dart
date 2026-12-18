import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pomalu/data/dtos/okr_node_dto.dart';
import 'package:pomalu/data/storage/file_okr_storage.dart';
import 'package:pomalu/domain/models/okr_node.dart';

void main() {
  test('saves and loads nodes', () async {
    final dir = await Directory.systemTemp.createTemp('pomalu_storage_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/data.json');
    final storage = FileOkrStorage(file.path);

    final nodes = <OkrNode>[
      const OkrNode(
        id: 'goal-1',
        title: 'Goal',
        type: NodeType.goal,
        isPinned: true,
        children: <OkrNode>[
          OkrNode(id: 'step-1', title: 'Step', type: NodeType.step),
        ],
      ),
    ];

    await storage.save(nodes);
    final loaded = await storage.load();

    expect(loaded, isNotNull);
    expect(loaded, hasLength(1));
    expect(loaded!.first.id, 'goal-1');
    expect(loaded.first.isPinned, isTrue);
    expect(loaded.first.children.first.title, 'Step');
  });

  test('returns null when file does not exist', () async {
    final storage = FileOkrStorage(
      '${Directory.systemTemp.path}/pomalu_missing_${DateTime.now().microsecondsSinceEpoch}.json',
    );
    final loaded = await storage.load();
    expect(loaded, isNull);
  });

  test('dto round trip preserves fields', () {
    final node = OkrNode(
      id: 'goal-1',
      title: 'Goal',
      type: NodeType.goal,
      status: NodeStatus.paused,
      progress: 40,
      targetDate: DateTime(2027, 2, 1),
      note: 'note',
      isPinned: true,
      children: const <OkrNode>[
        OkrNode(id: 'kr-1', title: 'KR', type: NodeType.keyResult),
      ],
    );

    final json = OkrNodeDto.toJson(node);
    final restored = OkrNodeDto.fromJson(json);

    expect(restored.id, node.id);
    expect(restored.title, node.title);
    expect(restored.type, node.type);
    expect(restored.status, node.status);
    expect(restored.progress, node.progress);
    expect(restored.targetDate, node.targetDate);
    expect(restored.note, node.note);
    expect(restored.isPinned, node.isPinned);
    expect(restored.children.single.id, 'kr-1');
  });
}
