import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/audit/data/models/audit_entry_model.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_filters.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';

/// La auditoría (`GET /audit`), paginada por el servidor. El backend decide qué ve quien pregunta (el propietario todas las
/// organizaciones, un administrador la suya): nada aquí filtra por organización.
class AuditService {
  final DioClient _client;

  AuditService({DioClient? client}) : _client = client ?? DioClient();

  /// Una página de cambios, el más reciente primero. [page] cuenta desde 0.
  Future<PageResult<AuditEntryModel>> getPage({required int page, required int size, required String search, required AuditFilters filters}) async {
    final response = await _client.get(
      ApiEndpoints.audit,
      queryParams: buildAuditQuery(page: page, size: size, search: search, filters: filters),
    );
    return PageResult.fromJson(ResponseParser.toMap(response.data), AuditEntryModel.fromJson, resource: 'auditoría');
  }
}
