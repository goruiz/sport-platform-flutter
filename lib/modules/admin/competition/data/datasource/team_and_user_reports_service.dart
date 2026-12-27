import 'package:de_rebote/core/network/api_endpoints.dart';
import 'package:de_rebote/core/network/dio_client.dart';
import 'package:de_rebote/core/network/response_parser.dart';
import 'package:de_rebote/modules/admin/competition/data/models/team_report_line.dart';
import 'package:de_rebote/modules/admin/competition/data/models/users_report.dart';

/// Los reportes de equipos y de usuarios. Los suma el backend (un reporte de todos los equipos no puede leer todos los
/// partidos en el teléfono) y ya los limita a lo que quien llama puede ver: un administrador solo recibe lo de su organización.
class TeamAndUserReportsService {
  final DioClient _client;

  TeamAndUserReportsService({DioClient? client}) : _client = client ?? DioClient();

  /// Una línea por equipo que quien mira puede ver.
  Future<List<TeamReportLine>> getTeamLines() async {
    final response = await _client.get(ApiEndpoints.teamsReport);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(TeamReportLine.fromJson).toList();
  }

  Future<UsersReport> getUsersReport() async {
    final response = await _client.get(ApiEndpoints.usersReport);
    return UsersReport.fromJson(ResponseParser.toMap(response.data));
  }
}
