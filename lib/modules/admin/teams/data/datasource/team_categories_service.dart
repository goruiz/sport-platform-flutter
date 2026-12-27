import 'package:de_rebote/core/network/api_endpoints.dart';
import 'package:de_rebote/core/network/dio_client.dart';
import 'package:de_rebote/core/network/response_parser.dart';
import 'package:de_rebote/modules/admin/teams/data/models/team_category_option.dart';

/// Las categorías, solo para elegirlas en el formulario de un equipo y filtrar por ellas. Gestionarlas es de su pantalla.
class TeamCategoriesService {
  final DioClient _client;

  TeamCategoriesService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<TeamCategoryOption>> getAll() async {
    final response = await _client.get(ApiEndpoints.categories);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(TeamCategoryOption.fromJson).toList();
  }
}
