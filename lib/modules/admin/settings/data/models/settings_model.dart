import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/settings/data/models/settings_values.dart';

/// Las reglas que rigen para la organización de quien pregunta.
class SettingsModel {
  final SettingsValues values;

  /// A qué organización pertenecen; null en los valores por defecto de la plataforma.
  final String? organizationId;

  /// La organización todavía no tiene reglas propias y usa las de la plataforma: al guardar, tendrá las suyas.
  final bool inheritedFromPlatform;

  const SettingsModel({required this.values, this.organizationId, required this.inheritedFromPlatform});

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'configuración');
    return SettingsModel(
      values: SettingsValues.fromJson(json),
      organizationId: reader.optionalString('organizationId'),
      inheritedFromPlatform: reader.flag('inheritedFromPlatform'),
    );
  }
}
