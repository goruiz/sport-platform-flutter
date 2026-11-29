import 'package:flutter/material.dart';
import 'package:sport_platform/core/services/theme_preference_storage.dart';
import 'package:sport_platform/core/theme/theme_preference.dart';

/// El aspecto que está usando la app. `MaterialApp` lo escucha para cambiar de tema al instante y el Perfil lo cambia con
/// [select]; la elección se guarda en el dispositivo. A diferencia del equipo activo, no depende de la sesión: sigue
/// elegida al cerrarla.
class ThemePreferenceNotifier extends ChangeNotifier {
  ThemePreference _preference = ThemePreference.defaultPreference;

  ThemePreference get preference => _preference;

  ThemeMode get themeMode => _preference.themeMode;

  /// Lee lo guardado. Se espera antes de abrir la app para que el primer cuadro ya salga con el aspecto elegido.
  Future<void> load() async {
    _preference = await ThemePreferenceStorage.load();
    notifyListeners();
  }

  Future<void> select(ThemePreference preference) async {
    if (preference == _preference) return;
    _preference = preference;
    notifyListeners();
    await ThemePreferenceStorage.save(preference);
  }
}
