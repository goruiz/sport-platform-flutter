import 'package:sport_platform/core/network/api_error_codes.dart';

/// Por qué el backend no deja ver un evento, con el código estable que manda. La app lo explica en el idioma del
/// usuario (`event_unavailable.<código>`) sin hablar de planes ni de pagos: eso es asunto del organizador.
enum EventAccessError {
  /// La organización dueña del evento tiene un inconveniente y el evento no está disponible por ahora.
  eventUnavailable('EVENT_UNAVAILABLE');

  const EventAccessError(this.code);

  final String code;

  /// El error que dice la respuesta de un fallo; null si es otro (sin conexión, un 500...).
  static EventAccessError? fromException(Object error) =>
      ApiErrorCodes.of(error).firstOf(values, (error) => error.code);

  String get translationKey => 'event_unavailable.$code';
}
