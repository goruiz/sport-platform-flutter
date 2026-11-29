import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_platform/core/theme/theme_preference.dart';

/// El aspecto que el usuario eligió (claro, oscuro o el del sistema), guardado para que la app abra así la próxima vez
/// (como `LocaleStorage` con el idioma). Sin una elección guardada abre con el aspecto del sistema.
class ThemePreferenceStorage {
  ThemePreferenceStorage._();

  static const _storageKey = 'theme_preference';

  static Future<ThemePreference> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemePreference.fromStorage(prefs.getString(_storageKey));
  }

  static Future<void> save(ThemePreference preference) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, preference.storageValue);
  }
}
