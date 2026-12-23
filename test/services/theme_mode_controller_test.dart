import 'package:canteen_go/services/theme_mode_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'dark mode preference is restored after recreating the controller',
    () async {
      SharedPreferences.setMockInitialValues({});
      final controller = ThemeModeController();

      await controller.load();
      expect(controller.themeMode, ThemeMode.light);

      await controller.setDarkMode(true);
      expect(controller.themeMode, ThemeMode.dark);
      controller.dispose();

      final restoredController = ThemeModeController();
      await restoredController.load();

      expect(restoredController.isDarkMode, isTrue);
      expect(restoredController.themeMode, ThemeMode.dark);
      restoredController.dispose();
    },
  );
}
