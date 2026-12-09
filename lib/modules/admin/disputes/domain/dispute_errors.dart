import 'package:sport_platform/core/constants/locale_keys.g.dart';

enum DisputeErrorCode {
  noteRequired('NOTE_REQUIRED', LocaleKeys.admin_disputes_validation_note_required),
  scoreIncomplete('SCORE_INCOMPLETE', LocaleKeys.admin_disputes_validation_score_incomplete),
  invalidScore('INVALID_SCORE', LocaleKeys.admin_disputes_validation_invalid_score),
  notOpen('NOT_OPEN', LocaleKeys.admin_disputes_errors_not_open),
  resultBeforeMatchEnd('RESULT_BEFORE_MATCH_END', LocaleKeys.admin_disputes_validation_result_before_match_end),
  drawNotAllowed('DRAW_NOT_ALLOWED', LocaleKeys.admin_disputes_validation_draw_not_allowed),
  penaltiesNotEnabled('PENALTIES_NOT_ENABLED', LocaleKeys.admin_disputes_validation_penalties_not_enabled),
  penaltiesIncomplete('PENALTIES_INCOMPLETE', LocaleKeys.admin_disputes_validation_penalties_incomplete),
  invalidPenaltyScore('INVALID_PENALTY_SCORE', LocaleKeys.admin_disputes_validation_invalid_penalty_score),
  penaltiesRequireLevelResult('PENALTIES_REQUIRE_LEVEL_RESULT', LocaleKeys.admin_disputes_validation_penalties_require_level_result),
  penaltiesMustDecide('PENALTIES_MUST_DECIDE', LocaleKeys.admin_disputes_validation_penalties_must_decide);

  const DisputeErrorCode(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;
}

int? parseNonNegativeInteger(String text) {
  final value = int.tryParse(text.trim());
  return value == null || value < 0 ? null : value;
}

bool hasCompletePair(String first, String second) =>
    first.trim().isEmpty == second.trim().isEmpty;
