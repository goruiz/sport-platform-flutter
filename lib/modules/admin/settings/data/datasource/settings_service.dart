import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/settings/data/models/settings_model.dart';
import 'package:sport_platform/modules/admin/settings/data/models/settings_values.dart';

/// Las reglas de los partidos (`/settings`).
class SettingsService {
  final DioClient _client;

  SettingsService({DioClient? client}) : _client = client ?? DioClient();

  /// Las reglas de la organización de quien pregunta (las de la plataforma mientras no tenga propias).
  Future<SettingsModel> get() async {
    final response = await _client.get(ApiEndpoints.settings);
    return SettingsModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Un administrador guarda las reglas de su organización; el propietario, los valores por defecto de todas.
  Future<SettingsModel> update(SettingsValues values) async {
    final response = await _client.put(ApiEndpoints.settings, data: values.toJson());
    return SettingsModel.fromJson(ResponseParser.toMap(response.data));
  }
}
