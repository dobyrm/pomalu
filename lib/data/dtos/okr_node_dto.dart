import '../../domain/models/okr_node.dart';

class OkrNodeDto {
  const OkrNodeDto._();

  static Map<String, Object?> toJson(OkrNode node) {
    return <String, Object?>{
      'id': node.id,
      'title': node.title,
      'type': node.type.name,
      'status': node.status.name,
      'progress': node.progress,
      'targetDate': node.targetDate?.toIso8601String(),
      'note': node.note,
      'isPinned': node.isPinned,
      'children': node.children.map(toJson).toList(),
    };
  }

  static OkrNode fromJson(Map<String, Object?> json) {
    final typeName = json['type'] as String? ?? NodeType.step.name;
    final statusName = json['status'] as String? ?? NodeStatus.active.name;
    final targetDateRaw = json['targetDate'] as String?;
    final childrenRaw = json['children'];
    final children = childrenRaw is List
        ? childrenRaw
              .whereType<Map<Object?, Object?>>()
              .map(
                (e) => fromJson(
                  e.map((key, value) => MapEntry(key.toString(), value)),
                ),
              )
              .toList()
        : const <OkrNode>[];
    return OkrNode(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: NodeType.values.firstWhere(
        (e) => e.name == typeName,
        orElse: () => NodeType.step,
      ),
      status: NodeStatus.values.firstWhere(
        (e) => e.name == statusName,
        orElse: () => NodeStatus.active,
      ),
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      targetDate: targetDateRaw == null
          ? null
          : DateTime.tryParse(targetDateRaw),
      note: json['note'] as String? ?? '',
      isPinned: json['isPinned'] as bool? ?? false,
      children: children,
    );
  }
}
