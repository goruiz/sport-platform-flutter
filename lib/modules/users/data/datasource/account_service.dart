import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/users/domain/enums/account_capability.dart';

/// Lo que la persona hace con su propia cuenta: contraseña, correo y eliminarla. Los rechazos del backend llegan como
/// excepción de la petición; `AccountError.fromException` dice cuál fue.
class AccountService {
  final DioClient _client;

  AccountService({DioClient? client}) : _client = client ?? DioClient();

  /// Cambiar la contraseña cierra todas las sesiones abiertas de la cuenta, también esta: el backend responde con una
  /// sesión nueva y su token (o null si no lo trae) es el que hay que guardar para no sacar a la persona de la app.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _client.put(
      ApiEndpoints.changePassword,
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
    final token = ResponseParser.toMap(response.data)['token'];
    return token is String ? token : null;
  }

  /// Borra la cuenta y sus datos personales. Pide la contraseña porque no se puede deshacer.
  Future<void> deleteAccount({required String password}) async {
    await _client.post(ApiEndpoints.deleteAccount, data: {'password': password});
  }

  /// Si el dueño del correo ya lo confirmó. Se lee del backend (no del token): el token guarda lo que era al iniciar.
  Future<bool> isEmailVerified() async {
    final response = await _client.get(ApiEndpoints.currentAccount);
    return ResponseParser.toMap(response.data)['emailVerified'] == true;
  }

  /// Lo extra que el rol de la cuenta le permite hacer. Se lee del backend (no del token): el rol puede haber cambiado
  /// desde que se inició la sesión.
  Future<Set<AccountCapability>> loadCapabilities() async {
    final response = await _client.get(ApiEndpoints.currentAccount);
    return AccountCapability.setFrom(ResponseParser.toMap(response.data)['capabilities']);
  }

  Future<void> resendEmailVerification() async {
    await _client.post(ApiEndpoints.resendEmailVerification);
  }

  /// Confirma el correo con el token del enlace que llegó por email.
  Future<void> verifyEmail(String token) async {
    await _client.post(ApiEndpoints.verifyEmail, data: {'token': token});
  }
}
