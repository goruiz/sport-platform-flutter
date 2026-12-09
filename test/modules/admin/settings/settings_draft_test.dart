import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/settings/data/models/settings_values.dart';
import 'package:sport_platform/modules/admin/settings/domain/setting_key.dart';
import 'package:sport_platform/modules/admin/settings/domain/settings_draft.dart';

void main() {
  const saved = SettingsValues(
    matchWaitMinutes: 10,
    maxSubstitutions: 3,
    drawsAllowed: true,
    extraTimeMinutes: 10,
    penaltiesEnabled: false,
    disputeWindowHours: 24,
  );

  test('tracks valid number edits and builds a complete replacement payload', () {
    final draft = SettingsDraft.fromValues(saved).withNumberText(SettingKey.matchWaitMinutes, '15');

    expect(draft.isValid, isTrue);
    expect(draft.differsFrom(saved), isTrue);
    expect(draft.toValues()?.matchWaitMinutes, 15);
    expect(draft.toValues()?.penaltiesEnabled, isFalse);
  });

  test('rejects empty, non-integer, and out-of-range values before saving', () {
    final initial = SettingsDraft.fromValues(saved);

    expect(initial.withNumberText(SettingKey.maxSubstitutions, '').problemOf(SettingKey.maxSubstitutions), SettingsFieldProblem.required);
    expect(initial.withNumberText(SettingKey.maxSubstitutions, '2.5').problemOf(SettingKey.maxSubstitutions), SettingsFieldProblem.notInteger);
    expect(initial.withNumberText(SettingKey.maxSubstitutions, '21').problemOf(SettingKey.maxSubstitutions), SettingsFieldProblem.aboveMax);
    expect(initial.withNumberText(SettingKey.disputeWindowHours, '0').problemOf(SettingKey.disputeWindowHours), SettingsFieldProblem.belowMin);
  });
}
