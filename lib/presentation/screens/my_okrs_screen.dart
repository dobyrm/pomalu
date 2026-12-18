import 'package:material_ui/material_ui.dart';

import '../../domain/models/okr_node.dart';
import '../state/app_state.dart';

class MyOkrsScreen extends StatelessWidget {
  const MyOkrsScreen({
    super.key,
    required this.state,
    required this.onCreate,
    required this.onEdit,
  });

  final AppState state;
  final Future<void> Function({String? parentId, NodeType? defaultType})
  onCreate;
  final Future<void> Function(OkrNode node) onEdit;

  @override
  Widget build(BuildContext context) {
    final filtered = state.nodes
        .where((n) => n.status == state.treeFilter)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final status in const [
                NodeStatus.active,
                NodeStatus.paused,
                NodeStatus.completed,
                NodeStatus.dropped,
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_statusLabel(status)),
                    selected: state.treeFilter == status,
                    onSelected: (_) => state.setTreeFilter(status),
                    showCheckmark: false,
                    selectedColor: const Color(0xFF1A1A1A),
                    labelStyle: TextStyle(
                      color: state.treeFilter == status
                          ? Colors.white
                          : const Color(0xFF6B7280),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Text(
                    'Nothing here yet.',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (state.treeFilter == NodeStatus.active) ...[
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => onCreate(),
                      child: const Text('Create a goal'),
                    ),
                  ],
                ],
              ),
            ),
          )
        else
          for (final node in filtered) ...[
            _NodeCard(
              node: node,
              depth: 0,
              state: state,
              onCreate: onCreate,
              onEdit: onEdit,
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  static String _statusLabel(NodeStatus status) {
    return switch (status) {
      NodeStatus.active => 'Active',
      NodeStatus.paused => 'Paused',
      NodeStatus.completed => 'Completed',
      NodeStatus.dropped => 'Dropped',
    };
  }
}

class _NodeCard extends StatelessWidget {
  const _NodeCard({
    required this.node,
    required this.depth,
    required this.state,
    required this.onCreate,
    required this.onEdit,
  });

  final OkrNode node;
  final int depth;
  final AppState state;
  final Future<void> Function({String? parentId, NodeType? defaultType})
  onCreate;
  final Future<void> Function(OkrNode node) onEdit;

  @override
  Widget build(BuildContext context) {
    final hasChildren = node.children.isNotEmpty;
    final isExpanded = state.expandedIds.contains(node.id);
    final isFocused = state.focusedStepId == node.id;
    final showProgress =
        node.type == NodeType.goal ||
        node.type == NodeType.keyResult ||
        hasChildren;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isFocused
                  ? const Color(0xFF1A1A1A)
                  : const Color(0xFFE5E7EB),
              width: isFocused ? 1.2 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasChildren)
                      InkWell(
                        onTap: () => state.toggleExpanded(node.id),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            isExpanded
                                ? Icons.expand_more
                                : Icons.chevron_right,
                            size: 20,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 28),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _TypeBadge(type: node.type),
                              if (node.isPinned && depth == 0)
                                const _MetaPill(
                                  icon: Icons.push_pin,
                                  label: 'Pinned',
                                ),
                              if (node.status != NodeStatus.active && depth > 0)
                                Text(
                                  '• ${_statusLabel(node.status)}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            node.title,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.35,
                              fontWeight: FontWeight.w500,
                              color: node.status == NodeStatus.completed
                                  ? const Color(0xFF6B7280)
                                  : const Color(0xFF1A1A1A),
                              decoration: node.status == NodeStatus.completed
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          if (node.note.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              node.note,
                              style: const TextStyle(
                                fontSize: 11,
                                height: 1.45,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                          if (showProgress) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value:
                                          (node.progress.clamp(0, 100)) / 100,
                                      minHeight: 6,
                                      backgroundColor: const Color(0xFFF3F4F6),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            Color(0xFF1A1A1A),
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 36,
                                  child: Text(
                                    '${node.progress}%',
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 28),
                  child: Row(
                    children: [
                      _ActionChipButton(
                        icon: Icons.add,
                        label: 'Add',
                        onTap: () => onCreate(
                          parentId: node.id,
                          defaultType: node.type == NodeType.goal
                              ? NodeType.keyResult
                              : NodeType.step,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (node.status == NodeStatus.active)
                        _ActionChipButton(
                          icon: Icons.center_focus_strong_outlined,
                          label: 'Focus',
                          muted: true,
                          onTap: () {
                            state.focusOnNode(node.id);
                          },
                        ),
                      const Spacer(),
                      if (depth == 0 && node.status == NodeStatus.active)
                        IconButton(
                          onPressed: () {
                            state.pinGoal(node.id);
                          },
                          icon: Icon(
                            Icons.push_pin,
                            size: 18,
                            color: node.isPinned
                                ? const Color(0xFF1A1A1A)
                                : const Color(0xFF6B7280),
                          ),
                          tooltip: 'Pin as main goal',
                          visualDensity: VisualDensity.compact,
                        ),
                      IconButton(
                        onPressed: () => onEdit(node),
                        icon: const Icon(
                          Icons.tune,
                          size: 18,
                          color: Color(0xFF6B7280),
                        ),
                        tooltip: 'Edit',
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasChildren && isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 18, top: 10),
            child: Container(
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              padding: const EdgeInsets.only(left: 12),
              child: Column(
                children: [
                  for (var i = 0; i < node.children.length; i++) ...[
                    _NodeCard(
                      node: node.children[i],
                      depth: depth + 1,
                      state: state,
                      onCreate: onCreate,
                      onEdit: onEdit,
                    ),
                    if (i < node.children.length - 1)
                      const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  static String _statusLabel(NodeStatus status) {
    return switch (status) {
      NodeStatus.active => 'Active',
      NodeStatus.paused => 'Paused',
      NodeStatus.completed => 'Completed',
      NodeStatus.dropped => 'Dropped',
    };
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});

  final NodeType type;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg, border) = switch (type) {
      NodeType.goal => (
        'GOAL',
        const Color(0xFF1A1A1A),
        Colors.white,
        const Color(0xFF1A1A1A),
      ),
      NodeType.keyResult => (
        'KR',
        const Color(0xFFF3F4F6),
        const Color(0xFF1A1A1A),
        const Color(0xFFE5E7EB),
      ),
      NodeType.step => (
        'STEP',
        Colors.white,
        const Color(0xFF6B7280),
        const Color(0xFFE5E7EB),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: const Color(0xFF1A1A1A)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  const _ActionChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.muted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final fg = muted ? const Color(0xFF6B7280) : const Color(0xFF1A1A1A);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: muted ? Colors.transparent : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
