import 'package:sport_platform/core/network/json_reader.dart';

/// Las seis reglas de los partidos, como el backend las guarda y las envía (`GET /settings`, `PUT /settings`).
class SettingsValues {
  final int matchWaitMinutes;
  final int maxSubstitutions;
  final bool drawsAllowed;
  final int extraTimeMinutes;
  final bool penaltiesEnabled;
  final int disputeWindowHours;

  const SettingsValues({
    required this.matchWaitMinutes,
    required this.maxSubstitutions,
    required this.drawsAllowed,
    required this.extraTimeMinutes,
    required this.penaltiesEnabled,
    required this.disputeWindowHours,
  });

  factory SettingsValues.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'configuración');
    return SettingsValues(
      matchWaitMinutes: reader.requiredInt('matchWaitMinutes'),
      maxSubstitutions: reader.requiredInt('maxSubstitutions'),
      drawsAllowed: reader.flag('drawsAllowed'),
      extraTimeMinutes: reader.requiredInt('extraTimeMinutes'),
      penaltiesEnabled: reader.flag('penaltiesEnabled'),
      disputeWindowHours: reader.requiredInt('disputeWindowHours'),
    );
  }

  /// La petición reemplaza las seis reglas a la vez.
  Map<String, dynamic> toJson() => {
        'matchWaitMinutes': matchWaitMinutes,
        'maxSubstitutions': maxSubstitutions,
        'drawsAllowed': drawsAllowed,
        'extraTimeMinutes': extraTimeMinutes,
        'penaltiesEnabled': penaltiesEnabled,
        'disputeWindowHours': disputeWindowHours,
      };

  @override
  bool operator ==(Object other) =>
      other is SettingsValues &&
      other.matchWaitMinutes == matchWaitMinutes &&
      other.maxSubstitutions == maxSubstitutions &&
      other.drawsAllowed == drawsAllowed &&
      other.extraTimeMinutes == extraTimeMinutes &&
      other.penaltiesEnabled == penaltiesEnabled &&
      other.disputeWindowHours == disputeWindowHours;

  @override
  int get hashCode => Object.hash(matchWaitMinutes, maxSubstitutions, drawsAllowed, extraTimeMinutes, penaltiesEnabled, disputeWindowHours);
}
