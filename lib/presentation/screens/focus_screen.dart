import 'package:material_ui/material_ui.dart';

import '../../domain/models/okr_node.dart';
import '../state/app_state.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key, required this.state, required this.onCreate});

  final AppState state;
  final Future<void> Function({String? parentId, NodeType? defaultType})
  onCreate;

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  bool _splitOpen = false;
  final TextEditingController _splitFirst = TextEditingController();
  final TextEditingController _splitSecond = TextEditingController();
  bool _promoteToGoal = false;
  double? _bumpValue;

  @override
  void dispose() {
    _splitFirst.dispose();
    _splitSecond.dispose();
    super.dispose();
  }

  void _resetSplitForm() {
    _splitOpen = false;
    _splitFirst.clear();
    _splitSecond.clear();
    _promoteToGoal = false;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    state.ensureFocusSelection();
    final goal = state.currentGoal;
    final activeGoals = state.activeGoals;
    final completion = state.pendingCompletion;

    if (completion != null) {
      _bumpValue ??= completion.parentProgress.toDouble();
      return _CompletionView(
        goal: goal,
        activeGoals: activeGoals,
        completion: completion,
        bumpValue: _bumpValue!,
        onBumpChanged: (v) => setState(() => _bumpValue = v),
        onGoalChanged: (id) {
          _resetSplitForm();
          _bumpValue = null;
          state.setActiveGoal(id);
        },
        onSave: () async {
          await state.resolveCompletion(
            parentId: completion.parentId,
            newProgress: _bumpValue!.round(),
          );
          _bumpValue = null;
          _resetSplitForm();
        },
        onSkip: () async {
          await state.resolveCompletion(parentId: completion.parentId);
          _bumpValue = null;
          _resetSplitForm();
        },
      );
    }

    _bumpValue = null;
    final focusedId = state.focusedStepId;
    final focused = focusedId == null ? null : state.findNodeById(focusedId);
    final path = focusedId == null ? <OkrNode>[] : state.pathTo(focusedId);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (activeGoals.isNotEmpty)
          _GoalSwitcher(
            goals: activeGoals,
            currentGoalId: goal?.id,
            onChanged: (id) {
              _resetSplitForm();
              state.setActiveGoal(id);
            },
          ),
        const SizedBox(height: 20),
        if (focused == null || goal == null)
          _EmptyFocus(
            hasGoal: goal != null,
            onAction: () {
              if (goal != null) {
                widget.onCreate(parentId: goal.id, defaultType: NodeType.step);
              } else {
                widget.onCreate(defaultType: NodeType.goal);
              }
            },
          )
        else ...[
          _Breadcrumbs(path: path),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: Column(
                children: [
                  const Text(
                    'YOUR ONE STEP RIGHT NOW',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: Color(0xFF6B7280),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    focused.title,
                    style: const TextStyle(
                      fontSize: 24,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                      letterSpacing: -0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (focused.note.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      focused.note,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: Color(0xFF6B7280),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              _resetSplitForm();
              await state.completeFocusedStep(focused.id);
            },
            icon: const Icon(Icons.check_rounded),
            label: const Text('Complete step'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => setState(() => _splitOpen = !_splitOpen),
            icon: const Icon(Icons.call_split_outlined),
            label: const Text('Split step'),
          ),
          if (_splitOpen) ...[
            const SizedBox(height: 12),
            _SplitForm(
              firstController: _splitFirst,
              secondController: _splitSecond,
              promoteToGoal: _promoteToGoal,
              onPromoteChanged: (v) => setState(() => _promoteToGoal = v),
              onCancel: () => setState(_resetSplitForm),
              onSave: () async {
                final first = _splitFirst.text.trim();
                final second = _splitSecond.text.trim();
                if (first.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter at least one smaller step'),
                    ),
                  );
                  return;
                }
                await state.splitStep(
                  stepId: focused.id,
                  firstTitle: first,
                  secondTitle: second.isEmpty ? null : second,
                  promoteToGoal: _promoteToGoal,
                );
                _resetSplitForm();
              },
            ),
          ],
          const SizedBox(height: 28),
          Center(
            child: TextButton.icon(
              onPressed: () => state.switchTab(AppTab.reset),
              icon: const Text('Stuck? Reset'),
              label: const Icon(Icons.arrow_forward, size: 16),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _GoalSwitcher extends StatelessWidget {
  const _GoalSwitcher({
    required this.goals,
    required this.currentGoalId,
    required this.onChanged,
  });

  final List<OkrNode> goals;
  final String? currentGoalId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: currentGoalId,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF6B7280),
            ),
            borderRadius: BorderRadius.circular(16),
            items: [
              for (final g in goals)
                DropdownMenuItem<String>(
                  value: g.id,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        g.isPinned ? Icons.push_pin : Icons.explore_outlined,
                        size: 14,
                        color: const Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: Text(
                          g.title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) onChanged(value);
            },
          ),
        ),
      ),
    );
  }
}

class _Breadcrumbs extends StatelessWidget {
  const _Breadcrumbs({required this.path});

  final List<OkrNode> path;

  @override
  Widget build(BuildContext context) {
    if (path.length <= 1) return const SizedBox.shrink();
    final ancestors = path.sublist(0, path.length - 1);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: [
        for (var i = 0; i < ancestors.length; i++) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              ancestors[i].title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
            ),
          ),
          if (i < ancestors.length - 1)
            const Text(
              '→',
              style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
            ),
        ],
      ],
    );
  }
}

class _EmptyFocus extends StatelessWidget {
  const _EmptyFocus({required this.hasGoal, required this.onAction});

  final bool hasGoal;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.air_outlined, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Quiet and clear',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasGoal
                  ? 'This goal has no active microsteps. Add one small step to move forward.'
                  : 'You have no active goals yet. Create one at your own pace.',
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF6B7280),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onAction,
              child: Text(hasGoal ? 'Add a microstep' : 'Create a goal'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplitForm extends StatelessWidget {
  const _SplitForm({
    required this.firstController,
    required this.secondController,
    required this.promoteToGoal,
    required this.onPromoteChanged,
    required this.onCancel,
    required this.onSave,
  });

  final TextEditingController firstController;
  final TextEditingController secondController;
  final bool promoteToGoal;
  final ValueChanged<bool> onPromoteChanged;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'SPLIT STEP',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onCancel,
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: 'Close',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const Text(
              'If a step feels too big, break it into smaller actions or turn it into a sub-goal.',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: firstController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'First smaller step...',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: secondController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Second step (optional)...',
              ),
            ),
            const SizedBox(height: 4),
            CheckboxListTile(
              value: promoteToGoal,
              onChanged: (v) => onPromoteChanged(v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              title: const Text(
                'Turn this step into a sub-goal',
                style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: onSave,
              child: const Text('Save and focus on the first'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletionView extends StatelessWidget {
  const _CompletionView({
    required this.goal,
    required this.activeGoals,
    required this.completion,
    required this.bumpValue,
    required this.onBumpChanged,
    required this.onGoalChanged,
    required this.onSave,
    required this.onSkip,
  });

  final OkrNode? goal;
  final List<OkrNode> activeGoals;
  final FocusCompletion completion;
  final double bumpValue;
  final ValueChanged<double> onBumpChanged;
  final ValueChanged<String> onGoalChanged;
  final VoidCallback onSave;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (activeGoals.isNotEmpty)
          _GoalSwitcher(
            goals: activeGoals,
            currentGoalId: goal?.id,
            onChanged: onGoalChanged,
          ),
        const SizedBox(height: 28),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3F4F6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Color(0xFF1A1A1A)),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Step completed',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You can update progress for:\n${completion.parentTitle}',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Color(0xFF6B7280),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Progress',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    Text(
                      '${bumpValue.round()}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: bumpValue,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '${bumpValue.round()}%',
                  onChanged: onBumpChanged,
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: onSave,
                  child: const Text('Save and continue'),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF6B7280),
                  ),
                  child: const Text('Skip'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
