import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeModeController extends ChangeNotifier {
  static const String _preferenceKey = 'canteengo_dark_mode';

  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      _isDarkMode = preferences.getBool(_preferenceKey) ?? false;
      notifyListeners();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'CanteenGo theme',
          context: ErrorDescription('while loading the saved theme mode'),
        ),
      );
    }
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;

    final previousValue = _isDarkMode;
    _isDarkMode = value;
    notifyListeners();

    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setBool(_preferenceKey, value);
      if (!saved) {
        throw StateError('Preferensi mode tampilan gagal disimpan.');
      }
    } catch (_) {
      _isDarkMode = previousValue;
      notifyListeners();
      rethrow;
    }
  }
}

class ThemeModeScope extends InheritedNotifier<ThemeModeController> {
  const ThemeModeScope({
    super.key,
    required ThemeModeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeModeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeModeScope>();
    assert(scope != null, 'ThemeModeScope is missing from the widget tree.');
    return scope!.notifier!;
  }
}
