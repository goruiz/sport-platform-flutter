import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Lo que le pasó a un registro (`AuditAction`).
enum AuditAction {
  created('CREATED', LocaleKeys.admin_audit_actions_created, StatusTone.ok),

  /// El último cambio de un registro que sigue existiendo: el backend no guarda los anteriores.
  updated('UPDATED', LocaleKeys.admin_audit_actions_updated, StatusTone.info),
  deleted('DELETED', LocaleKeys.admin_audit_actions_deleted, StatusTone.live);

  const AuditAction(this.apiCode, this.translationKey, this.tone);

  final String apiCode;
  final String translationKey;
  final StatusTone tone;

  static AuditAction? fromApi(String? code) {
    for (final action in values) {
      if (action.apiCode == code) return action;
    }
    return null;
  }
}
