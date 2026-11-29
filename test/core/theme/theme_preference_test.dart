import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_platform/core/services/theme_preference_storage.dart';
import 'package:sport_platform/core/theme/theme_preference.dart';
import 'package:sport_platform/core/theme/theme_preference_notifier.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ThemePreference', () {
    test('sin elección guardada (o con un valor desconocido) sigue al sistema', () {
      expect(ThemePreference.fromStorage(null), ThemePreference.system);
      expect(ThemePreference.fromStorage('sepia'), ThemePreference.system);
      expect(ThemePreference.defaultPreference, ThemePreference.system);
    });

    test('cada preferencia se guarda y se lee por su valor', () {
      for (final preference in ThemePreference.values) {
        expect(ThemePreference.fromStorage(preference.storageValue), preference);
      }
    });

    test('cada preferencia corresponde a un modo de Material', () {
      expect(ThemePreference.light.themeMode, ThemeMode.light);
      expect(ThemePreference.dark.themeMode, ThemeMode.dark);
      expect(ThemePreference.system.themeMode, ThemeMode.system);
    });
  });

  group('ThemePreferenceStorage', () {
    test('sin nada guardado devuelve la preferencia por defecto', () async {
      expect(await ThemePreferenceStorage.load(), ThemePreference.system);
    });

    test('lo que se guarda se vuelve a leer', () async {
      await ThemePreferenceStorage.save(ThemePreference.dark);
      expect(await ThemePreferenceStorage.load(), ThemePreference.dark);
    });
  });

  group('ThemePreferenceNotifier', () {
    test('abre con el aspecto del sistema hasta que lee lo guardado', () async {
      SharedPreferences.setMockInitialValues({'theme_preference': 'dark'});
      final notifier = ThemePreferenceNotifier();

      expect(notifier.themeMode, ThemeMode.system);
      await notifier.load();
      expect(notifier.preference, ThemePreference.dark);
      expect(notifier.themeMode, ThemeMode.dark);
    });

    test('elegir un aspecto avisa a quien escucha y lo guarda en el dispositivo', () async {
      final notifier = ThemePreferenceNotifier();
      var notifications = 0;
      notifier.addListener(() => notifications++);

      await notifier.select(ThemePreference.light);

      expect(notifications, 1);
      expect(notifier.themeMode, ThemeMode.light);
      expect(await ThemePreferenceStorage.load(), ThemePreference.light);
    });

    test('el botón rápido pasa de claro a oscuro y de oscuro a claro, aunque la preferencia siga al sistema', () async {
      final notifier = ThemePreferenceNotifier();
      expect(notifier.preference, ThemePreference.system);

      await notifier.toggleFrom(Brightness.light);
      expect(notifier.preference, ThemePreference.dark);
      expect(await ThemePreferenceStorage.load(), ThemePreference.dark);

      await notifier.toggleFrom(Brightness.dark);
      expect(notifier.preference, ThemePreference.light);
      expect(await ThemePreferenceStorage.load(), ThemePreference.light);
    });

    test('volver a elegir el mismo aspecto no avisa de nada', () async {
      final notifier = ThemePreferenceNotifier();
      var notifications = 0;
      notifier.addListener(() => notifications++);

      await notifier.select(ThemePreference.system);

      expect(notifications, 0);
    });
  });
}
