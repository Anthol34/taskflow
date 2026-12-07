import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/settings_screen.dart';
import 'package:taskflow/core/user_preferences.dart';

class InMemoryUserPreferences implements UserPreferences {
  String _name = 'Estudiante';
  bool _darkMode = false;

  @override
  Future<String> readName() async => _name;

  @override
  Future<void> saveName(String name) async {
    _name = name.trim();
  }

  @override
  Future<bool> readDarkMode() async => _darkMode;

  @override
  Future<void> saveDarkMode(bool isDark) async {
    _darkMode = isDark;
  }
}

void main() {
  group('UserPreferencesController y SettingsScreen', () {
    test('carga valor inicial y persiste nombre y modo oscuro', () async {
      final storage = InMemoryUserPreferences();
      final controller = UserPreferencesController(storage);

      await controller.load();
      expect(controller.userName, 'Estudiante');
      expect(controller.isDarkMode, isFalse);

      await controller.saveName('Anthony');
      await controller.setDarkMode(true);

      final reloadedController = UserPreferencesController(storage);
      await reloadedController.load();
      expect(reloadedController.userName, 'Anthony');
      expect(reloadedController.isDarkMode, isTrue);
    });

    testWidgets(
      'SettingsScreen muestra nombre guardado y permite actualizarlo',
      (tester) async {
        final storage = InMemoryUserPreferences();
        final controller = UserPreferencesController(storage);
        await controller.load();

        await tester.pumpWidget(
          ChangeNotifierProvider<UserPreferencesController>.value(
            value: controller,
            child: const MaterialApp(home: SettingsScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Estudiante'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'María');
        await tester.tap(find.text('Guardar'));
        await tester.pumpAndSettle();

        expect(controller.userName, 'María');
        expect(find.text('Nombre guardado'), findsOneWidget);
      },
    );
  });
}
