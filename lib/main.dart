import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'data/repositories/file_okr_repository.dart';
import 'data/storage/file_okr_storage.dart';
import 'domain/use_cases/manage_okr_use_case.dart';
import 'presentation/state/app_state.dart';
import 'presentation/widgets/app_shell.dart';

void main() {
  runApp(const PomaluApp());
}

class PomaluApp extends StatefulWidget {
  const PomaluApp({super.key});

  @override
  State<PomaluApp> createState() => _PomaluAppState();
}

class _PomaluAppState extends State<PomaluApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    final storage = FileOkrStorage(_defaultStoragePath());
    final repository = FileOkrRepository(storage);
    final useCase = ManageOkrUseCase(repository);
    _state = AppState(useCase);
    _state.load();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF1A1A1A);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      surface: const Color(0xFFF8F9FA),
    );
    return MaterialApp(
      title: 'pomalu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        canvasColor: const Color(0xFFF8F9FA),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F9FA),
          foregroundColor: Color(0xFF1A1A1A),
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF3F4F6),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1A1A1A)),
          ),
          labelStyle: const TextStyle(color: Color(0xFF6B7280)),
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF1A1A1A),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF1A1A1A),
            minimumSize: const Size.fromHeight(48),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        dividerColor: const Color(0xFFE5E7EB),
      ),
      home: AppShell(state: _state),
    );
  }

  static String _defaultStoragePath() {
    final env = Platform.environment;
    final String base;
    if (Platform.isIOS || Platform.isAndroid) {
      base = Directory.systemTemp.path;
    } else {
      final home = env['HOME'] ?? env['USERPROFILE'];
      base = (home == null || home.isEmpty) ? Directory.systemTemp.path : home;
    }
    return '$base${Platform.pathSeparator}pomalu_data.json';
  }
}
