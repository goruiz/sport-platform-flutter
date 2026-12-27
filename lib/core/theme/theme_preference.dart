import 'package:material_ui/material_ui.dart';

/// Cómo elige la app su aspecto: claro, oscuro o el que tenga el sistema. Por defecto, el del sistema.
enum ThemePreference {
  light('light', ThemeMode.light),
  dark('dark', ThemeMode.dark),
  system('system', ThemeMode.system);

  /// Lo que se guarda en el dispositivo.
  final String storageValue;
  final ThemeMode themeMode;

  const ThemePreference(this.storageValue, this.themeMode);

  static const ThemePreference defaultPreference = ThemePreference.system;

  /// La preferencia guardada; sin una (o con un valor que ya no existe) vale la de por defecto.
  static ThemePreference fromStorage(String? value) {
    for (final preference in values) {
      if (preference.storageValue == value) return preference;
    }
    return defaultPreference;
  }
}
