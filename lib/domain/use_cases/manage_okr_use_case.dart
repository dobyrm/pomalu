import '../models/okr_node.dart';
import '../repositories/okr_repository.dart';
import 'okr_tree.dart';

class ManageOkrUseCase {
  ManageOkrUseCase(this._repository);

  final OkrRepository _repository;
  List<OkrNode> _nodes = const <OkrNode>[];
  int _counter = 0;
  bool _loaded = false;

  List<OkrNode> get roots => List<OkrNode>.unmodifiable(_nodes);

  Future<void> load() async {
    if (_loaded) return;
    await _repository.load();
    final stored = _repository.getRoots();
    if (stored.isNotEmpty) {
      _nodes = stored;
      _counter = _maxCounter(_nodes);
    } else {
      _nodes = _seed();
      _counter = _maxCounter(_nodes);
      await _repository.saveRoots(_nodes);
    }
    _loaded = true;
  }

  OkrNode? findNodeById(String id) => OkrTree.findNodeById(_nodes, id);

  List<OkrNode> pathTo(String id) => OkrTree.pathTo(_nodes, id);

  List<({OkrNode node, int depth})> flattenedActive() =>
      OkrTree.flattenedActive(_nodes);

  OkrNode? findFirstActiveStep(OkrNode node) =>
      OkrTree.findFirstActiveStep(node);

  Future<void> addNode({
    required String title,
    required NodeType type,
    required NodeStatus status,
    required int progress,
    DateTime? targetDate,
    String note = '',
    String? parentId,
  }) async {
    final node = OkrNode(
      id: _createId(type),
      title: title,
      type: type,
      status: status,
      progress: progress.clamp(0, 100),
      targetDate: targetDate,
      note: note,
    );
    _nodes = parentId == null
        ? OkrTree.addRoot(_nodes, node)
        : OkrTree.addNode(_nodes, parentId: parentId, node: node);
    await _repository.saveRoots(_nodes);
  }

  Future<void> updateNode({
    required String nodeId,
    required String title,
    required NodeType type,
    required NodeStatus status,
    required int progress,
    DateTime? targetDate,
    String note = '',
  }) async {
    _nodes = OkrTree.updateNode(_nodes, nodeId, (node) {
      return node.copyWith(
        title: title,
        type: type,
        status: status,
        progress: progress.clamp(0, 100),
        targetDate: targetDate,
        note: note,
      );
    });
    await _repository.saveRoots(_nodes);
  }

  Future<void> deleteNode(String nodeId) async {
    _nodes = OkrTree.removeNode(_nodes, nodeId);
    await _repository.saveRoots(_nodes);
  }

  Future<void> pinGoal(String goalId) async {
    _nodes = OkrTree.pinGoal(_nodes, goalId);
    await _repository.saveRoots(_nodes);
  }

  Future<void> completeStep(String stepId) async {
    _nodes = OkrTree.completeStep(_nodes, stepId);
    await _repository.saveRoots(_nodes);
  }

  Future<void> updateProgress(String nodeId, int progress) async {
    _nodes = OkrTree.updateProgress(_nodes, nodeId, progress);
    await _repository.saveRoots(_nodes);
  }

  Future<void> splitStep({
    required String stepId,
    required String firstTitle,
    String? secondTitle,
    required bool promoteToGoal,
  }) async {
    _nodes = OkrTree.splitStep(
      _nodes,
      stepId: stepId,
      firstTitle: firstTitle,
      secondTitle: secondTitle,
      promoteToGoal: promoteToGoal,
      createId: _createId,
    );
    await _repository.saveRoots(_nodes);
  }

  Future<void> applyReset({
    required String nodeId,
    required int progress,
    required String note,
    required String action,
    String? newStepTitle,
  }) async {
    _nodes = OkrTree.applyReset(
      _nodes,
      nodeId: nodeId,
      progress: progress,
      note: note,
      action: action,
      newStepTitle: newStepTitle,
      createId: _createId,
    );
    await _repository.saveRoots(_nodes);
  }

  String _createId(NodeType type) {
    _counter++;
    final prefix = switch (type) {
      NodeType.goal => 'goal',
      NodeType.keyResult => 'kr',
      NodeType.step => 'step',
    };
    return '$prefix-$_counter';
  }

  static int _maxCounter(List<OkrNode> nodes) {
    var maxValue = 0;
    void walk(List<OkrNode> list) {
      for (final node in list) {
        final parts = node.id.split('-');
        if (parts.length > 1) {
          final value = int.tryParse(parts.last);
          if (value != null && value > maxValue) {
            maxValue = value;
          }
        }
        walk(node.children);
      }
    }

    walk(nodes);
    return maxValue;
  }

  static List<OkrNode> _seed() {
    return <OkrNode>[
      OkrNode(
        id: 'goal-1',
        title: 'Launch my own mini project',
        type: NodeType.goal,
        progress: 48,
        targetDate: DateTime(2027, 2, 1),
        note: 'Move toward first users calmly, without burnout.',
        isPinned: true,
        children: const <OkrNode>[
          OkrNode(
            id: 'kr-1-1',
            title: 'Get 20 beta users',
            type: NodeType.keyResult,
            progress: 35,
            note: '7 interested friends so far.',
            children: <OkrNode>[
              OkrNode(
                id: 'step-1-1',
                title: 'Write an announcement post',
                type: NodeType.step,
                status: NodeStatus.completed,
                progress: 100,
              ),
              OkrNode(
                id: 'step-1-2',
                title: 'Send invites to 5 friends',
                type: NodeType.step,
              ),
            ],
          ),
          OkrNode(
            id: 'kr-1-2',
            title: 'Build the MVP site',
            type: NodeType.keyResult,
            progress: 60,
            note: 'This KR is broken down into a sub-goal with steps.',
            children: <OkrNode>[
              OkrNode(
                id: 'step-2-1',
                title: 'Design the main screen',
                type: NodeType.goal,
                progress: 50,
                children: <OkrNode>[
                  OkrNode(
                    id: 'step-2-1-1',
                    title: 'Sketch a layout in Figma',
                    type: NodeType.step,
                  ),
                  OkrNode(
                    id: 'step-2-1-2',
                    title: 'Pick a pair of fonts',
                    type: NodeType.step,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      const OkrNode(
        id: 'goal-2',
        title: 'Keep a calm daily rhythm',
        type: NodeType.goal,
        progress: 50,
        note: 'A small daily practice with no pressure.',
        children: <OkrNode>[
          OkrNode(
            id: 'kr-2-1',
            title: 'Read 15 minutes before sleep',
            type: NodeType.keyResult,
            progress: 50,
            children: <OkrNode>[
              OkrNode(
                id: 'step-2-2-1',
                title: 'Read 10 pages tonight',
                type: NodeType.step,
              ),
            ],
          ),
        ],
      ),
      const OkrNode(
        id: 'goal-3',
        title: 'Learn the basics of design systems',
        type: NodeType.goal,
        status: NodeStatus.paused,
        progress: 20,
        note: 'Paused until the project launch.',
      ),
    ];
  }
}
