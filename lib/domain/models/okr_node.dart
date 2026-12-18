enum NodeType { goal, keyResult, step }

enum NodeStatus { active, paused, completed, dropped }

class OkrNode {
  const OkrNode({
    required this.id,
    required this.title,
    required this.type,
    this.status = NodeStatus.active,
    this.progress = 0,
    this.targetDate,
    this.note = '',
    this.isPinned = false,
    this.children = const <OkrNode>[],
  });

  final String id;
  final String title;
  final NodeType type;
  final NodeStatus status;
  final int progress;
  final DateTime? targetDate;
  final String note;
  final bool isPinned;
  final List<OkrNode> children;

  bool get hasChildren => children.isNotEmpty;

  OkrNode copyWith({
    String? title,
    NodeType? type,
    NodeStatus? status,
    int? progress,
    Object? targetDate = _unset,
    String? note,
    bool? isPinned,
    List<OkrNode>? children,
  }) {
    return OkrNode(
      id: id,
      title: title ?? this.title,
      type: type ?? this.type,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      targetDate: identical(targetDate, _unset)
          ? this.targetDate
          : targetDate as DateTime?,
      note: note ?? this.note,
      isPinned: isPinned ?? this.isPinned,
      children: children ?? this.children,
    );
  }

  static const Object _unset = Object();
}
