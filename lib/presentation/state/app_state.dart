import 'package:flutter/foundation.dart';

import '../../domain/models/okr_node.dart';
import '../../domain/use_cases/manage_okr_use_case.dart';

enum AppTab { focus, myOkrs, reset }

class FocusCompletion {
  const FocusCompletion({
    required this.completedStepId,
    required this.parentId,
    required this.parentTitle,
    required this.parentProgress,
  });

  final String completedStepId;
  final String parentId;
  final String parentTitle;
  final int parentProgress;
}

class AppState extends ChangeNotifier {
  AppState(this._useCase);

  final ManageOkrUseCase _useCase;
  bool _ready = false;

  AppTab activeTab = AppTab.focus;
  NodeStatus treeFilter = NodeStatus.active;
  String? activeGoalId;
  String? focusedStepId;
  final Set<String> expandedIds = <String>{};
  FocusCompletion? pendingCompletion;
  String? resetSelectedId;

  bool get isReady => _ready;
  List<OkrNode> get nodes => _useCase.roots;

  List<OkrNode> get activeGoals =>
      nodes.where((n) => n.status == NodeStatus.active).toList();

  OkrNode? get currentGoal {
    final goals = activeGoals;
    if (goals.isEmpty) return null;
    for (final g in goals) {
      if (g.id == activeGoalId) return g;
    }
    for (final g in goals) {
      if (g.isPinned) return g;
    }
    return goals.first;
  }

  Future<void> load() async {
    try {
      await _useCase.load();
    } catch (_) {
      // Keep the app usable even if local storage is unavailable.
    }
    _ready = true;
    for (final id in const <String>['goal-1', 'kr-1-2', 'step-2-1', 'kr-1-1']) {
      if (findNodeById(id) != null) {
        expandedIds.add(id);
      }
    }
    ensureFocusSelection();
    notifyListeners();
  }

  OkrNode? findNodeById(String id) => _useCase.findNodeById(id);

  List<OkrNode> pathTo(String id) => _useCase.pathTo(id);

  void switchTab(AppTab tab) {
    activeTab = tab;
    notifyListeners();
  }

  void setTreeFilter(NodeStatus status) {
    treeFilter = status;
    notifyListeners();
  }

  void toggleExpanded(String id) {
    if (!expandedIds.remove(id)) {
      expandedIds.add(id);
    }
    notifyListeners();
  }

  void setActiveGoal(String goalId) {
    activeGoalId = goalId;
    final goal = findNodeById(goalId);
    final step = goal == null ? null : _useCase.findFirstActiveStep(goal);
    focusedStepId = step?.id;
    pendingCompletion = null;
    notifyListeners();
  }

  Future<void> pinGoal(String goalId) async {
    await _useCase.pinGoal(goalId);
    activeGoalId = goalId;
    notifyListeners();
  }

  void focusOnNode(String nodeId) {
    final path = pathTo(nodeId);
    if (path.isEmpty) return;
    activeGoalId = path.first.id;
    focusedStepId = nodeId;
    activeTab = AppTab.focus;
    pendingCompletion = null;
    notifyListeners();
  }

  void ensureFocusSelection() {
    final goal = currentGoal;
    if (goal == null) {
      focusedStepId = null;
      return;
    }
    activeGoalId = goal.id;
    final focused = focusedStepId == null ? null : findNodeById(focusedStepId!);
    if (focused != null) {
      final path = pathTo(focusedStepId!);
      if (focused.status == NodeStatus.active &&
          path.isNotEmpty &&
          path.first.id == goal.id &&
          focused.type == NodeType.step) {
        return;
      }
    }
    focusedStepId = _useCase.findFirstActiveStep(goal)?.id;
  }

  Future<void> completeFocusedStep(String stepId) async {
    final path = pathTo(stepId);
    if (path.isEmpty) return;
    final parent = path.length > 1 ? path[path.length - 2] : null;
    await _useCase.completeStep(stepId);
    if (parent != null) {
      pendingCompletion = FocusCompletion(
        completedStepId: stepId,
        parentId: parent.id,
        parentTitle: parent.title,
        parentProgress: parent.progress,
      );
    } else {
      focusedStepId = null;
    }
    notifyListeners();
  }

  Future<void> resolveCompletion({
    required String parentId,
    int? newProgress,
  }) async {
    if (newProgress != null) {
      await _useCase.updateProgress(parentId, newProgress);
    }
    pendingCompletion = null;
    focusedStepId = null;
    ensureFocusSelection();
    notifyListeners();
  }

  Future<void> addNode({
    required String title,
    required NodeType type,
    required NodeStatus status,
    required int progress,
    DateTime? targetDate,
    String note = '',
    String? parentId,
  }) async {
    await _useCase.addNode(
      title: title,
      type: type,
      status: status,
      progress: progress,
      targetDate: targetDate,
      note: note,
      parentId: parentId,
    );
    if (parentId != null) {
      expandedIds.add(parentId);
    } else {
      treeFilter = status;
      if (type == NodeType.goal && status == NodeStatus.active) {
        activeGoalId ??= nodes.isNotEmpty ? nodes.first.id : null;
      }
    }
    notifyListeners();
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
    await _useCase.updateNode(
      nodeId: nodeId,
      title: title,
      type: type,
      status: status,
      progress: progress,
      targetDate: targetDate,
      note: note,
    );
    notifyListeners();
  }

  Future<void> deleteNode(String nodeId) async {
    await _useCase.deleteNode(nodeId);
    if (focusedStepId == nodeId) focusedStepId = null;
    if (activeGoalId == nodeId) activeGoalId = null;
    pendingCompletion = null;
    ensureFocusSelection();
    notifyListeners();
  }

  Future<void> splitStep({
    required String stepId,
    required String firstTitle,
    String? secondTitle,
    required bool promoteToGoal,
  }) async {
    await _useCase.splitStep(
      stepId: stepId,
      firstTitle: firstTitle,
      secondTitle: secondTitle,
      promoteToGoal: promoteToGoal,
    );
    expandedIds.add(stepId);
    final node = findNodeById(stepId);
    if (node != null && node.children.isNotEmpty) {
      focusedStepId = node.children.first.id;
    }
    notifyListeners();
  }

  List<({OkrNode node, int depth})> flattenedActive() =>
      _useCase.flattenedActive();

  void ensureResetSelection() {
    final flat = flattenedActive();
    if (flat.isEmpty) {
      resetSelectedId = null;
      return;
    }
    final exists = flat.any((e) => e.node.id == resetSelectedId);
    if (!exists) {
      resetSelectedId = flat.first.node.id;
    }
  }

  void setResetSelected(String id) {
    resetSelectedId = id;
    notifyListeners();
  }

  Future<void> applyReset({
    required String nodeId,
    required int progress,
    required String note,
    required String action,
    String? newStepTitle,
  }) async {
    final path = pathTo(nodeId);
    if (path.isEmpty) return;
    final rootId = path.first.id;

    await _useCase.applyReset(
      nodeId: nodeId,
      progress: progress,
      note: note,
      action: action,
      newStepTitle: newStepTitle,
    );

    if (action == 'new-step') {
      final updated = findNodeById(nodeId);
      if (updated != null && updated.children.isNotEmpty) {
        focusedStepId = updated.children.first.id;
      }
      expandedIds.add(nodeId);
      activeGoalId = rootId;
      activeTab = AppTab.focus;
      pendingCompletion = null;
    } else if (action == 'pause') {
      treeFilter = NodeStatus.paused;
      activeTab = AppTab.myOkrs;
      if (focusedStepId != null &&
          pathTo(focusedStepId!).any((n) => n.id == nodeId)) {
        focusedStepId = null;
      }
    } else if (action == 'drop') {
      treeFilter = NodeStatus.dropped;
      activeTab = AppTab.myOkrs;
      if (focusedStepId != null &&
          pathTo(focusedStepId!).any((n) => n.id == nodeId)) {
        focusedStepId = null;
      }
    }
    ensureFocusSelection();
    notifyListeners();
  }
}
