import '../models/okr_node.dart';

typedef NodeIdGenerator = String Function(NodeType type);

class OkrTree {
  const OkrTree._();

  static ({OkrNode node, List<OkrNode> path})? findById(
    List<OkrNode> nodes,
    String id, [
    List<OkrNode> path = const <OkrNode>[],
  ]) {
    for (final node in nodes) {
      final nextPath = <OkrNode>[...path, node];
      if (node.id == id) return (node: node, path: nextPath);
      final found = findById(node.children, id, nextPath);
      if (found != null) return found;
    }
    return null;
  }

  static OkrNode? findNodeById(List<OkrNode> nodes, String id) {
    return findById(nodes, id)?.node;
  }

  static List<OkrNode> pathTo(List<OkrNode> nodes, String id) {
    return findById(nodes, id)?.path ?? const <OkrNode>[];
  }

  static List<OkrNode> addNode(
    List<OkrNode> nodes, {
    required String parentId,
    required OkrNode node,
  }) {
    return _updateNode(nodes, parentId, (parent) {
      return parent.copyWith(children: <OkrNode>[...parent.children, node]);
    });
  }

  static List<OkrNode> addRoot(List<OkrNode> nodes, OkrNode node) {
    return <OkrNode>[node, ...nodes];
  }

  static List<OkrNode> updateNode(
    List<OkrNode> nodes,
    String nodeId,
    OkrNode Function(OkrNode node) transform,
  ) {
    return _updateNode(nodes, nodeId, transform);
  }

  static List<OkrNode> removeNode(List<OkrNode> nodes, String id) {
    var changed = false;
    final result = <OkrNode>[];
    for (final node in nodes) {
      if (node.id == id) {
        changed = true;
        continue;
      }
      if (node.children.isNotEmpty) {
        final updatedChildren = removeNode(node.children, id);
        if (!identical(updatedChildren, node.children)) {
          result.add(node.copyWith(children: updatedChildren));
          changed = true;
          continue;
        }
      }
      result.add(node);
    }
    return changed ? result : nodes;
  }

  static List<OkrNode> pinGoal(List<OkrNode> nodes, String goalId) {
    return nodes
        .map((node) => node.copyWith(isPinned: node.id == goalId))
        .toList();
  }

  static List<OkrNode> completeStep(List<OkrNode> nodes, String stepId) {
    return _updateNode(nodes, stepId, (node) {
      return node.copyWith(status: NodeStatus.completed, progress: 100);
    });
  }

  static List<OkrNode> updateProgress(
    List<OkrNode> nodes,
    String nodeId,
    int progress,
  ) {
    return _updateNode(nodes, nodeId, (node) {
      return node.copyWith(progress: progress.clamp(0, 100));
    });
  }

  static List<OkrNode> splitStep(
    List<OkrNode> nodes, {
    required String stepId,
    required String firstTitle,
    String? secondTitle,
    required bool promoteToGoal,
    required NodeIdGenerator createId,
  }) {
    return _updateNode(nodes, stepId, (node) {
      final newChildren = <OkrNode>[
        OkrNode(
          id: createId(NodeType.step),
          title: firstTitle,
          type: NodeType.step,
        ),
        if (secondTitle != null && secondTitle.isNotEmpty)
          OkrNode(
            id: createId(NodeType.step),
            title: secondTitle,
            type: NodeType.step,
          ),
        ...node.children,
      ];
      return node.copyWith(
        type: promoteToGoal ? NodeType.goal : node.type,
        children: newChildren,
      );
    });
  }

  static List<OkrNode> applyReset(
    List<OkrNode> nodes, {
    required String nodeId,
    required int progress,
    required String note,
    required String action,
    String? newStepTitle,
    required NodeIdGenerator createId,
  }) {
    return _updateNode(nodes, nodeId, (node) {
      final updated = node.copyWith(
        progress: progress.clamp(0, 100),
        note: note,
      );
      if (action == 'new-step') {
        final title = (newStepTitle ?? '').trim();
        if (title.isEmpty) return updated;
        return updated.copyWith(
          children: <OkrNode>[
            OkrNode(
              id: createId(NodeType.step),
              title: title,
              type: NodeType.step,
            ),
            ...updated.children,
          ],
        );
      }
      if (action == 'pause') {
        return updated.copyWith(status: NodeStatus.paused);
      }
      if (action == 'drop') {
        return updated.copyWith(status: NodeStatus.dropped);
      }
      return updated;
    });
  }

  static OkrNode? findFirstActiveStep(OkrNode node) {
    if (node.status == NodeStatus.active && node.type == NodeType.step) {
      final hasActiveChild = node.children.any(
        (c) => c.status == NodeStatus.active,
      );
      if (!hasActiveChild) return node;
    }
    for (final child in node.children) {
      if (child.status != NodeStatus.active) continue;
      final found = findFirstActiveStep(child);
      if (found != null) return found;
    }
    if (node.status == NodeStatus.active && node.type == NodeType.step) {
      return node;
    }
    return null;
  }

  static List<({OkrNode node, int depth})> flattenedActive(
    List<OkrNode> nodes,
  ) {
    final result = <({OkrNode node, int depth})>[];
    void walk(List<OkrNode> list, int depth) {
      for (final n in list) {
        if (n.status == NodeStatus.active) {
          result.add((node: n, depth: depth));
          walk(n.children, depth + 1);
        }
      }
    }

    walk(nodes, 0);
    return result;
  }

  static List<OkrNode> _updateNode(
    List<OkrNode> nodes,
    String id,
    OkrNode Function(OkrNode node) transform,
  ) {
    var changed = false;
    final result = <OkrNode>[];
    for (final node in nodes) {
      if (node.id == id) {
        result.add(transform(node));
        changed = true;
        continue;
      }
      if (node.children.isNotEmpty) {
        final updatedChildren = _updateNode(node.children, id, transform);
        if (!identical(updatedChildren, node.children)) {
          result.add(node.copyWith(children: updatedChildren));
          changed = true;
          continue;
        }
      }
      result.add(node);
    }
    return changed ? result : nodes;
  }
}
