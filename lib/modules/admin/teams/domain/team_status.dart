import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Los estados que el backend acepta para un equipo (`TeamStatus`). La columna es texto libre: lo que escribió otro cliente y
/// no está aquí se muestra tal cual ([parse] devuelve null).
enum TeamStatus {
  active('ACTIVE', LocaleKeys.admin_common_active, StatusTone.ok),
  inactive('INACTIVE', LocaleKeys.admin_common_inactive, StatusTone.mute);

  const TeamStatus(this.apiValue, this.translationKey, this.tone);

  final String apiValue;
  final String translationKey;
  final StatusTone tone;

  /// El estado que dice [rawStatus] sin importar mayúsculas ni espacios; null si no es uno de la plataforma.
  static TeamStatus? parse(String? rawStatus) {
    final normalized = rawStatus?.trim().toUpperCase();
    for (final status in values) {
      if (status.apiValue == normalized) return status;
    }
    return null;
  }
}

/// Los estados de un jugador (el backend solo acepta estos dos al cambiarlo). Como el del equipo, la columna es texto libre.
enum TeamPlayerStatus {
  active('ACTIVE', LocaleKeys.admin_common_active, StatusTone.ok),
  inactive('INACTIVE', LocaleKeys.admin_common_inactive, StatusTone.mute);

  const TeamPlayerStatus(this.apiValue, this.translationKey, this.tone);

  final String apiValue;
  final String translationKey;
  final StatusTone tone;

  static TeamPlayerStatus? parse(String? rawStatus) {
    final normalized = rawStatus?.trim().toUpperCase();
    for (final status in values) {
      if (status.apiValue == normalized) return status;
    }
    return null;
  }

  /// El estado al que pasa un jugador cuando el administrador lo cambia: uno activo pasa a inactivo y cualquier otro a activo.
  static TeamPlayerStatus flipped(TeamPlayerStatus? current) => current == TeamPlayerStatus.active ? inactive : active;
}
