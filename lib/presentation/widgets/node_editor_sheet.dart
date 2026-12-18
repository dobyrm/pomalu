import 'package:material_ui/material_ui.dart';

import '../../domain/models/okr_node.dart';
import '../state/app_state.dart';

class NodeEditorSheet extends StatefulWidget {
  const NodeEditorSheet({
    super.key,
    required this.state,
    this.node,
    this.parentId,
    this.initialType = NodeType.goal,
  });

  final AppState state;
  final OkrNode? node;
  final String? parentId;
  final NodeType initialType;

  bool get isEdit => node != null;

  @override
  State<NodeEditorSheet> createState() => _NodeEditorSheetState();
}

class _NodeEditorSheetState extends State<NodeEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late NodeType _type;
  late NodeStatus _status;
  late double _progress;
  DateTime? _targetDate;

  @override
  void initState() {
    super.initState();
    final node = widget.node;
    _titleController = TextEditingController(text: node?.title ?? '');
    _noteController = TextEditingController(text: node?.note ?? '');
    _type = node?.type ?? widget.initialType;
    _status = node?.status ?? NodeStatus.active;
    _progress = (node?.progress ?? 0).toDouble();
    _targetDate = node?.targetDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _targetDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      helpText: 'Target date (optional)',
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please enter a title')));
      return;
    }
    final note = _noteController.text.trim();
    final progress = _progress.round();
    if (widget.isEdit) {
      widget.state.updateNode(
        nodeId: widget.node!.id,
        title: title,
        type: _type,
        status: _status,
        progress: progress,
        targetDate: _targetDate,
        note: note,
      );
    } else {
      widget.state.addNode(
        title: title,
        type: _type,
        status: _status,
        progress: progress,
        targetDate: _targetDate,
        note: note,
        parentId: widget.parentId,
      );
    }
    Navigator.of(context).pop();
  }

  void _delete() {
    final node = widget.node;
    if (node == null) return;
    widget.state.deleteNode(node.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.isEdit ? 'Edit item' : 'New item',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  tooltip: 'Close',
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              autofocus: !widget.isEdit,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Short and clear...',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<NodeType>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                        value: NodeType.goal,
                        child: Text('Goal'),
                      ),
                      DropdownMenuItem(
                        value: NodeType.keyResult,
                        child: Text('Key Result'),
                      ),
                      DropdownMenuItem(
                        value: NodeType.step,
                        child: Text('Microstep'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _type = value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<NodeStatus>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(
                        value: NodeStatus.active,
                        child: Text('Active'),
                      ),
                      DropdownMenuItem(
                        value: NodeStatus.paused,
                        child: Text('Paused'),
                      ),
                      DropdownMenuItem(
                        value: NodeStatus.completed,
                        child: Text('Completed'),
                      ),
                      DropdownMenuItem(
                        value: NodeStatus.dropped,
                        child: Text('Dropped'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _status = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Progress',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                Text(
                  '${_progress.round()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
            Slider(
              value: _progress,
              min: 0,
              max: 100,
              divisions: 20,
              label: '${_progress.round()}%',
              onChanged: (value) => setState(() => _progress = value),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Target date (optional)',
                  suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                ),
                child: Text(
                  _targetDate == null ? 'Not set' : _formatDate(_targetDate!),
                  style: TextStyle(
                    color: _targetDate == null
                        ? const Color(0xFF9CA3AF)
                        : const Color(0xFF1A1A1A),
                  ),
                ),
              ),
            ),
            if (_targetDate != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() => _targetDate = null),
                  child: const Text('Clear date'),
                ),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note or reason for status change',
                hintText: 'A short note, no pressure...',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _save,
              child: Text(widget.isEdit ? 'Save changes' : 'Create'),
            ),
            if (widget.isEdit) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _delete,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                  ),
                  child: const Text('Delete item'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
