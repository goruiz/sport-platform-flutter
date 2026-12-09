import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Los estados que el backend acepta para una organización (`OrganizationStatus`). La columna es texto libre, así que una
/// fila escrita por otro cliente puede traer otra cosa: [fromApi] la devuelve como null.
enum OrganizationStatus {
  active('ACTIVE', LocaleKeys.admin_organizations_status_active, StatusTone.ok),
  suspended('SUSPENDED', LocaleKeys.admin_organizations_status_suspended, StatusTone.warn);

  const OrganizationStatus(this.apiValue, this.translationKey, this.tone);

  final String apiValue;
  final String translationKey;
  final StatusTone tone;

  /// El estado de toda organización nueva: el alta no lo envía y el backend la deja activa.
  static const OrganizationStatus initial = OrganizationStatus.active;

  static OrganizationStatus? fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    for (final status in values) {
      if (status.apiValue == normalized) return status;
    }
    return null;
  }
}
