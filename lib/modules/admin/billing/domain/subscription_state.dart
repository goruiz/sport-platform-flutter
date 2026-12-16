import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Por qué una organización tiene su plan (`SubscriptionState` del backend).
enum SubscriptionState {
  trial('TRIAL', LocaleKeys.admin_billing_state_trial, StatusTone.info),
  active('ACTIVE', LocaleKeys.admin_billing_state_active, StatusTone.ok),
  grace('GRACE', LocaleKeys.admin_billing_state_grace, StatusTone.warn),
  free('FREE', LocaleKeys.admin_billing_state_free, StatusTone.mute),
  forcedPro('FORCED_PRO', LocaleKeys.admin_billing_state_forced_pro, StatusTone.ok),
  forcedFree('FORCED_FREE', LocaleKeys.admin_billing_state_forced_free, StatusTone.live);

  const SubscriptionState(this.apiCode, this.translationKey, this.tone);

  final String apiCode;
  final String translationKey;
  final StatusTone tone;

  /// Un plan que el propietario fijó a mano: no se renueva con dinero y no tiene fecha que seguir.
  bool get isForcedByHand => this == forcedPro || this == forcedFree;

  static SubscriptionState? fromApi(String? code) {
    for (final state in values) {
      if (state.apiCode == code) return state;
    }
    return null;
  }
}
