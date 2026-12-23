import 'package:flutter/material.dart';

import 'role_selection_page.dart';
import 'services/theme_mode_controller.dart';

void main() {
  runApp(const CanteenGoApp());
}

class CanteenGoApp extends StatefulWidget {
  const CanteenGoApp({super.key});

  @override
  State<CanteenGoApp> createState() => _CanteenGoAppState();
}

class _CanteenGoAppState extends State<CanteenGoApp> {
  final ThemeModeController _themeController = ThemeModeController();

  @override
  void initState() {
    super.initState();
    _themeController.load();
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CanteenGo',
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: _themeController.themeMode,
        builder: (context, child) =>
            ThemeModeScope(controller: _themeController, child: child!),
        home: const RoleSelectionPage(),
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDarkMode = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF9B7DD4),
      brightness: brightness,
      surface: isDarkMode ? const Color(0xFF1E1B24) : const Color(0xFFFCFCFC),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDarkMode
          ? const Color(0xFF121116)
          : const Color(0xFFFCFCFC),
      appBarTheme: AppBarTheme(
        backgroundColor: isDarkMode
            ? const Color(0xFF121116)
            : const Color(0xFFFCFCFC),
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
