import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/disputes/data/models/admin_dispute_model.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';

class AdminDisputesService {
  final DioClient _client;

  AdminDisputesService({DioClient? client}) : _client = client ?? DioClient();

  Future<PageResult<AdminDisputeModel>> getPage({
    required int page,
    required int size,
    required String search,
    AdminDisputeStatus? status,
  }) async {
    final query = <String, dynamic>{'page': page, 'size': size};
    if (search.trim().isNotEmpty) query['search'] = search.trim();
    if (status != null) query['status'] = status.apiValue;
    final response = await _client.get(ApiEndpoints.adminDisputes, queryParams: query);
    return PageResult.fromJson(
      ResponseParser.toMap(response.data),
      AdminDisputeModel.fromJson,
      resource: 'disputas',
    );
  }

  Future<AdminDisputeCounts> getCounts(String search) async {
    final query = search.trim().isEmpty ? null : {'search': search.trim()};
    final response = await _client.get(ApiEndpoints.adminDisputeCounts, queryParams: query);
    return AdminDisputeCounts.fromJson(ResponseParser.toMap(response.data));
  }

  Future<AdminDisputeModel> resolve(String id, ResolveAdminDisputeRequest request) async {
    final response = await _client.patch(ApiEndpoints.adminDisputeResolve(id), data: request.toJson());
    return AdminDisputeModel.fromJson(ResponseParser.toMap(response.data));
  }
}
