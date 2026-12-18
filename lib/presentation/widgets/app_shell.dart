import 'package:material_ui/material_ui.dart';

import '../../domain/models/okr_node.dart';
import '../state/app_state.dart';
import '../screens/focus_screen.dart';
import '../screens/my_okrs_screen.dart';
import '../screens/reset_screen.dart';
import 'node_editor_sheet.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.state});

  final AppState state;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppState get state => widget.state;

  @override
  void initState() {
    super.initState();
    state.addListener(_onStateChanged);
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != state) {
      oldWidget.state.removeListener(_onStateChanged);
      state.addListener(_onStateChanged);
    }
  }

  @override
  void dispose() {
    state.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    setState(() {});
  }

  Future<void> _openCreate({String? parentId, NodeType? defaultType}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => NodeEditorSheet(
        state: state,
        parentId: parentId,
        initialType:
            defaultType ?? (parentId == null ? NodeType.goal : NodeType.step),
      ),
    );
  }

  Future<void> _openEdit(OkrNode node) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => NodeEditorSheet(state: state, node: node),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!state.isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final tab = state.activeTab;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text(
          'pomalu',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            letterSpacing: -0.2,
          ),
        ),
        actions: [
          if (tab == AppTab.myOkrs)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: () => _openCreate(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('New goal'),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: tab.index,
          children: [
            FocusScreen(state: state, onCreate: _openCreate),
            MyOkrsScreen(
              state: state,
              onCreate: _openCreate,
              onEdit: _openEdit,
            ),
            ResetScreen(state: state),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.index,
        onDestinationSelected: (index) => state.switchTab(AppTab.values[index]),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFF3F4F6),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.center_focus_strong_outlined),
            selectedIcon: Icon(Icons.center_focus_strong),
            label: 'Focus',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_tree_outlined),
            selectedIcon: Icon(Icons.account_tree),
            label: 'My OKRs',
          ),
          NavigationDestination(
            icon: Icon(Icons.refresh_outlined),
            selectedIcon: Icon(Icons.refresh),
            label: 'Reset',
          ),
        ],
      ),
    );
  }
}
