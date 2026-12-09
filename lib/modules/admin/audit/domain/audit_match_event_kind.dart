import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// El tipo de evento de partido con que una línea `MATCH_EVENT` precisa lo que cambió (su `kind`).
enum AuditMatchEventKind {
  goal('GOAL', LocaleKeys.admin_audit_kinds_goal),
  assist('ASSIST', LocaleKeys.admin_audit_kinds_assist),
  yellowCard('YELLOW_CARD', LocaleKeys.admin_audit_kinds_yellow_card),
  redCard('RED_CARD', LocaleKeys.admin_audit_kinds_red_card),
  foul('FOUL', LocaleKeys.admin_audit_kinds_foul),
  substitution('SUBSTITUTION', LocaleKeys.admin_audit_kinds_substitution);

  const AuditMatchEventKind(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;

  static AuditMatchEventKind? fromApi(String? code) {
    for (final kind in values) {
      if (kind.apiCode == code) return kind;
    }
    return null;
  }
}
