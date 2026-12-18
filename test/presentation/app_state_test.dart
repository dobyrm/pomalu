import 'package:flutter_test/flutter_test.dart';
import 'package:pomalu/data/repositories/file_okr_repository.dart';
import 'package:pomalu/data/storage/okr_storage.dart';
import 'package:pomalu/domain/models/okr_node.dart';
import 'package:pomalu/domain/use_cases/manage_okr_use_case.dart';
import 'package:pomalu/presentation/state/app_state.dart';

class _MemoryStorage implements OkrStorage {
  List<OkrNode>? _nodes;

  @override
  Future<List<OkrNode>?> load() async => _nodes;

  @override
  Future<void> save(List<OkrNode> nodes) async {
    _nodes = nodes;
  }
}

AppState _buildState() {
  final repository = FileOkrRepository(_MemoryStorage());
  return AppState(ManageOkrUseCase(repository));
}

void main() {
  test('loads and selects focus', () async {
    final state = _buildState();
    await state.load();

    expect(state.isReady, isTrue);
    expect(state.currentGoal, isNotNull);
    expect(state.focusedStepId, isNotNull);
  });

  test('complete step creates completion and resolve clears it', () async {
    final state = _buildState();
    await state.load();

    final focused = state.focusedStepId!;
    await state.completeFocusedStep(focused);

    expect(state.pendingCompletion, isNotNull);
    final parentId = state.pendingCompletion!.parentId;

    await state.resolveCompletion(parentId: parentId, newProgress: 80);

    expect(state.pendingCompletion, isNull);
    expect(state.findNodeById(parentId)!.progress, 80);
  });

  test('reset creates a new microstep and focuses it', () async {
    final state = _buildState();
    await state.load();

    await state.applyReset(
      nodeId: 'kr-1-1',
      progress: 50,
      note: 'blocked',
      action: 'new-step',
      newStepTitle: 'Do a tiny thing',
    );

    expect(state.activeTab, AppTab.focus);
    final focused = state.findNodeById(state.focusedStepId!);
    expect(focused, isNotNull);
    expect(focused!.title, 'Do a tiny thing');
    expect(focused.type, NodeType.step);
  });

  test('reset pause updates status and tab', () async {
    final state = _buildState();
    await state.load();

    await state.applyReset(
      nodeId: 'goal-2',
      progress: 20,
      note: 'later',
      action: 'pause',
    );

    expect(state.findNodeById('goal-2')!.status, NodeStatus.paused);
    expect(state.activeTab, AppTab.myOkrs);
    expect(state.treeFilter, NodeStatus.paused);
  });
}
