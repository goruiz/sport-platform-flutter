import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_counts_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_organization_count_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_organization_browse.dart';
import 'package:sport_platform/modules/admin/users/domain/user_section.dart';

/// Las cuentas: la lista paginada de cada pestaña, sus conteos, el alta, la edición, la suspensión y el borrado.
class AdminUsersService {
  final DioClient _client;

  AdminUsersService({DioClient? client}) : _client = client ?? DioClient();

  /// Una página de las cuentas de [section], ordenadas por nombre. El backend nunca responde más que su tamaño máximo.
  /// Con [organization] la página se limita a las cuentas de esa organización (o a las del propietario).
  Future<PageResult<AdminUserModel>> getPage(
    UserSection section, {
    required int page,
    required int size,
    required String search,
    UserOrganizationSelection? organization,
  }) async {
    final response = await _client.get(
      ApiEndpoints.usersBySection(section.apiPath),
      queryParams: {'page': page, 'size': size, ..._searchParams(search), if (organization != null) 'organization': organization.param},
    );
    return PageResult.fromJson(ResponseParser.toMap(response.data), (json) => AdminUserModel.fromJson(json), resource: 'página de usuarios');
  }

  /// Cuántas cuentas de [section] tiene cada organización para la búsqueda; solo el propietario puede pedirlo.
  Future<List<UserOrganizationCountModel>> getOrganizationCounts(UserSection section, {required String search}) async {
    final response = await _client.get(ApiEndpoints.usersOrganizationCounts(section.apiPath), queryParams: _searchParams(search));
    return [
      for (final row in ResponseParser.toList(response.data).whereType<Map<String, dynamic>>()) UserOrganizationCountModel.fromJson(row),
    ];
  }

  /// El número de cada pestaña. Solo depende de la búsqueda, no de la página.
  Future<UserCountsModel> getCounts(String search) async {
    final response = await _client.get(ApiEndpoints.usersCounts, queryParams: _searchParams(search));
    return UserCountsModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Una búsqueda en blanco no se envía.
  Map<String, dynamic> _searchParams(String search) {
    final trimmed = search.trim();
    return trimmed.isEmpty ? const {} : {'search': trimmed};
  }

  /// El backend envía la contraseña temporal por correo.
  Future<AdminUserModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.users, data: request);
    return AdminUserModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<AdminUserModel> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.userById(id), data: request);
    return AdminUserModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Suspende la cuenta (no puede iniciar sesión y se cierran sus sesiones) o la reactiva. Responde la cuenta sola, sin roles.
  Future<AdminUserModel> changeSuspension(String id, {required bool suspended}) async {
    final response = await _client.patch(ApiEndpoints.userSuspension(id), data: {'suspended': suspended});
    return AdminUserModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado **físico**: la cuenta, sus roles y sus tokens salen de la base y no hay vuelta atrás.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.userById(id));
}
