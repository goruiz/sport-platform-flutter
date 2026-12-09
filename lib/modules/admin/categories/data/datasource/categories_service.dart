import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/categories/data/models/category_model.dart';

/// El CRUD de categorías. El backend rechaza con un 400 `IN_USE` borrar una que un equipo o un evento activo usa.
class CategoriesService {
  final DioClient _client;

  CategoriesService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<CategoryModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.categories);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(CategoryModel.fromJson).toList();
  }

  Future<CategoryModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.categories, data: request);
    return CategoryModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<CategoryModel> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.categoryById(id), data: request);
    return CategoryModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado lógico: libera el nombre.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.categoryById(id));
}
