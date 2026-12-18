import 'package:material_ui/material_ui.dart';

import '../../domain/models/okr_node.dart';
import '../state/app_state.dart';

class ResetScreen extends StatefulWidget {
  const ResetScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends State<ResetScreen> {
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _newStepController = TextEditingController();
  double _progress = 0;
  String? _loadedForId;

  @override
  void dispose() {
    _noteController.dispose();
    _newStepController.dispose();
    super.dispose();
  }

  void _syncFromSelection(OkrNode node) {
    if (_loadedForId == node.id) return;
    _loadedForId = node.id;
    _progress = node.progress.toDouble();
    _noteController.text = node.note;
    _newStepController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    state.ensureResetSelection();
    final flat = state.flattenedActive();

    if (flat.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: const [
          Text(
            'Gentle reset',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'If you feel stuck, that is normal. Pick what feels blocked and choose one easy next step.',
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: 20),
          Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No active goals to reset right now.',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }

    final selectedId = state.resetSelectedId ?? flat.first.node.id;
    final selected = flat.firstWhere(
      (e) => e.node.id == selectedId,
      orElse: () => flat.first,
    );
    _syncFromSelection(selected.node);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const Text(
          'Gentle reset',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'If you feel stuck, that is normal. Pick what feels blocked and choose one easy next step.',
          style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionLabel('1. Which goal or KR feels stuck?'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey<String>(selected.node.id),
                  initialValue: selected.node.id,
                  isExpanded: true,
                  decoration: const InputDecoration(),
                  items: [
                    for (final item in flat)
                      DropdownMenuItem<String>(
                        value: item.node.id,
                        child: Text(
                          '${'  ' * (item.depth > 3 ? 3 : item.depth)}${_typePrefix(item.node.type)} ${item.node.title}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    state.setResetSelected(value);
                    final node = state.findNodeById(value);
                    if (node != null) {
                      setState(() {
                        _loadedForId = null;
                        _syncFromSelection(node);
                      });
                    }
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Expanded(
                      child: _SectionLabel('2. Update progress (optional)'),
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
                  onChanged: (v) => setState(() => _progress = v),
                ),
                const SizedBox(height: 4),
                const _SectionLabel('3. What is getting in the way?'),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  minLines: 2,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'For example: not clear where to start...',
                  ),
                ),
                const SizedBox(height: 18),
                const _SectionLabel('4. One fresh small step'),
                const SizedBox(height: 8),
                TextField(
                  controller: _newStepController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'What can you do in 5 minutes?',
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => _apply('new-step', selected.node.id),
                  child: const Text('Create a new microstep in focus'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _apply('pause', selected.node.id),
                        child: const Text('Pause'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _apply('drop', selected.node.id),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF6B7280),
                        ),
                        child: const Text('Close goal'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _apply(String action, String nodeId) async {
    final newStep = _newStepController.text.trim();
    if (action == 'new-step' && newStep.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write a small next step first')),
      );
      return;
    }
    await widget.state.applyReset(
      nodeId: nodeId,
      progress: _progress.round(),
      note: _noteController.text.trim(),
      action: action,
      newStepTitle: newStep,
    );
    _loadedForId = null;
    _newStepController.clear();
  }

  static String _typePrefix(NodeType type) {
    return switch (type) {
      NodeType.goal => '[Goal]',
      NodeType.keyResult => '[KR]',
      NodeType.step => '[Step]',
    };
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: Color(0xFF6B7280),
      ),
    );
  }
}
