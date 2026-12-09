import 'package:dio/dio.dart';
import 'package:sport_platform/core/network/api_error_codes.dart';

/// Por qué el backend rechazó una acción de gestión, ya separado en lo que cada pantalla necesita para explicarlo:
///
///  - [fieldCodes]: un 400 de validación trae `data: {campo: CÓDIGO}`; el código va bajo su campo del formulario.
///  - [messageCode]: un 400, 403 o 404 sin campo trae su código en `message` (`IN_USE`, `NOT_THE_CREATOR`…).
///
/// El backend responde **códigos estables**, nunca frases: la pantalla los traduce a su idioma con su propio mapa.
class AdminFailure {
  final int? statusCode;
  final String? messageCode;
  final Map<String, String> fieldCodes;

  const AdminFailure({required this.statusCode, required this.messageCode, required this.fieldCodes});

  /// Lee cualquier error; si no es de una petición, no trae nada y se trata como un fallo inesperado.
  factory AdminFailure.of(Object error) {
    if (error is! DioException) return const AdminFailure(statusCode: null, messageCode: null, fieldCodes: {});
    final body = error.response?.data;
    final fieldCodes = <String, String>{};
    String? messageCode;
    if (body is Map<String, dynamic>) {
      final message = body['message'];
      if (message is String) messageCode = message;
      final data = body['data'];
      if (data is Map) {
        for (final entry in data.entries) {
          if (entry.key is String && entry.value is String) fieldCodes[entry.key as String] = entry.value as String;
        }
      }
    }
    return AdminFailure(statusCode: error.response?.statusCode, messageCode: messageCode, fieldCodes: fieldCodes);
  }

  /// La petición no llegó al servidor: sin red o sin respuesta a tiempo.
  bool get isUnreachable => statusCode == null;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;

  /// Todos los códigos que dijo el backend (el del mensaje y los de cada campo).
  Set<String> get codes => {?messageCode, ...fieldCodes.values};

  /// El primer valor de [values] cuyo código dijo el backend; null si ninguno.
  T? firstOf<T extends Enum>(Iterable<T> values, String Function(T value) codeOf) {
    final said = codes;
    for (final value in values) {
      if (said.contains(codeOf(value))) return value;
    }
    return null;
  }

  /// Lo mismo que [ApiErrorCodes] para quien ya usa esa clase.
  ApiErrorCodes get asApiErrorCodes => ApiErrorCodes(codes: codes, statusCode: statusCode);
}
