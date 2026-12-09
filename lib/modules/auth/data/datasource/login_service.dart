import 'package:dio/dio.dart';
import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/api_error_codes.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/core/services/auth_storage.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/modules/auth/domain/enums/client_type.dart';

/// Inicia sesión y deja guardada la sesión.
///
/// Lo usan el login y el registro por invitación (que entra solo al terminar de crear la cuenta).
class LoginService {
  final DioClient _client;

  LoginService({DioClient? client}) : _client = client ?? DioClient();

  /// Entra como usuario de la app y, si el backend dice que la cuenta es de un administrador, reintenta como administrador:
  /// la persona no elige cliente, la cuenta lo decide. Así los jugadores (casi todos) no gastan una petición de más.
  ///
  /// Lanza la excepción de la petición si el backend rechaza las credenciales.
  Future<void> signIn({required String email, required String password}) async {
    final token = await _requestToken(ClientType.mobileApp, email, password).onError<DioException>(
      (error, _) async {
        if (!_isAdministratorOnMobileApp(error)) throw error;
        return _requestToken(ClientType.adminPanel, email, password);
      },
    );
    await AuthStorage.saveToken(token);
    await UserSession.loadFromToken(token);
  }

  Future<String> _requestToken(ClientType clientType, String email, String password) async {
    final response = await _client.post(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
        'clientType': clientType.apiValue,
      },
    );
    return ResponseParser.toMap(response.data)['token'] as String;
  }

  bool _isAdministratorOnMobileApp(DioException error) {
    final codes = ApiErrorCodes.of(error);
    return codes.statusCode == 403 && codes.codes.contains(ClientType.adminCannotUseMobileAppCode);
  }
}
