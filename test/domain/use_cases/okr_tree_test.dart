import 'package:flutter_test/flutter_test.dart';
import 'package:pomalu/domain/models/okr_node.dart';
import 'package:pomalu/domain/use_cases/okr_tree.dart';

void main() {
  test('findFirstActiveStep returns a leaf active step', () {
    const goal = OkrNode(
      id: 'goal-1',
      title: 'Goal',
      type: NodeType.goal,
      children: <OkrNode>[
        OkrNode(
          id: 'kr-1',
          title: 'KR',
          type: NodeType.keyResult,
          children: <OkrNode>[
            OkrNode(id: 'step-1', title: 'Step', type: NodeType.step),
          ],
        ),
      ],
    );

    final step = OkrTree.findFirstActiveStep(goal);

    expect(step?.id, 'step-1');
  });

  test('splitStep inserts new steps and can promote to goal', () {
    const roots = <OkrNode>[
      OkrNode(id: 'step-1', title: 'Big step', type: NodeType.step),
    ];
    var counter = 0;

    final updated = OkrTree.splitStep(
      roots,
      stepId: 'step-1',
      firstTitle: 'First',
      secondTitle: 'Second',
      promoteToGoal: true,
      createId: (_) {
        counter++;
        return 'new-$counter';
      },
    );

    final node = OkrTree.findNodeById(updated, 'step-1');
    expect(node, isNotNull);
    expect(node!.type, NodeType.goal);
    expect(node.children.map((n) => n.title), <String>['First', 'Second']);
  });

  test('applyReset new-step prepends step and updates note/progress', () {
    const roots = <OkrNode>[
      OkrNode(id: 'kr-1', title: 'KR', type: NodeType.keyResult, progress: 10),
    ];

    final updated = OkrTree.applyReset(
      roots,
      nodeId: 'kr-1',
      progress: 30,
      note: 'blocked',
      action: 'new-step',
      newStepTitle: 'Tiny step',
      createId: (_) => 'step-new',
    );

    final node = OkrTree.findNodeById(updated, 'kr-1');
    expect(node, isNotNull);
    expect(node!.progress, 30);
    expect(node.note, 'blocked');
    expect(node.children.first.id, 'step-new');
    expect(node.children.first.title, 'Tiny step');
  });
}
