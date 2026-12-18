import 'package:flutter_test/flutter_test.dart';
import 'package:pomalu/domain/models/okr_node.dart';

void main() {
  test('copyWith updates selected fields and preserves others', () {
    final original = OkrNode(
      id: 'goal-1',
      title: 'Goal',
      type: NodeType.goal,
      status: NodeStatus.active,
      progress: 10,
      targetDate: DateTime(2027, 1, 1),
      note: 'note',
      isPinned: true,
      children: const <OkrNode>[
        OkrNode(id: 'kr-1', title: 'KR', type: NodeType.keyResult),
      ],
    );

    final updated = original.copyWith(title: 'Updated', progress: 40);

    expect(updated.id, 'goal-1');
    expect(updated.title, 'Updated');
    expect(updated.progress, 40);
    expect(updated.status, NodeStatus.active);
    expect(updated.targetDate, original.targetDate);
    expect(updated.note, 'note');
    expect(updated.isPinned, isTrue);
    expect(updated.children.single.id, 'kr-1');
  });

  test('copyWith can clear targetDate', () {
    final original = OkrNode(
      id: 'goal-1',
      title: 'Goal',
      type: NodeType.goal,
      targetDate: DateTime(2027, 1, 1),
    );

    final updated = original.copyWith(targetDate: null);

    expect(updated.targetDate, isNull);
  });
}
