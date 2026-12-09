import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';

/// Los límites de lo que se escribe, repetidos del backend (`@Size`): si uno cambia, cambia el otro.
class EventLimits {
  EventLimits._();

  static const int nameMaxLength = 200;
  static const int descriptionMaxLength = 255;
  static const int minPlayersPerTeam = 1;
}

/// Los campos del formulario, con el nombre con que el backend los reporta en un 400 de validación.
class EventFormField {
  EventFormField._();

  static const String name = 'name';
  static const String description = 'description';
  static const String eventFormat = 'idEventFormat';
  static const String status = 'status';
  static const String startDate = 'startDate';
  static const String endDate = 'endDate';
  static const String minPlayers = 'minPlayersPerTeam';
  static const String maxPlayers = 'maxPlayersPerTeam';
  static const String isPublic = 'isPublic';
  static const String venues = 'sportComplexIds';
}

/// El fin no puede ser anterior al inicio (se comparan los días).
bool isEndBeforeStart(DateTime? start, DateTime? end) {
  if (start == null || end == null) return false;
  return DateTime(
    end.year,
    end.month,
    end.day,
  ).isBefore(DateTime(start.year, start.month, start.day));
}

/// El máximo de jugadores no puede ser menor que el mínimo.
bool isMaxBelowMin(int? min, int? max) =>
    min != null && max != null && max < min;

/// El alta. El estado no se pregunta: lo dicen las fechas ([status]). [venueIds] es null cuando no se pudieron leer los
/// complejos: entonces no se envía, para no crear el evento creyendo que no tiene ninguno.
Map<String, dynamic> buildCreateEventRequest({
  required String name,
  required String description,
  required String eventFormatId,
  required EventStatus status,
  required DateTime startDate,
  required DateTime endDate,
  required int? minPlayers,
  required int? maxPlayers,
  required bool isPublic,
  required List<String>? venueIds,
}) {
  final trimmedDescription = description.trim();
  return {
    'name': name.trim(),
    'description': trimmedDescription.isEmpty ? null : trimmedDescription,
    ..._commonFields(
      eventFormatId,
      status,
      startDate,
      endDate,
      minPlayers,
      maxPlayers,
      isPublic,
      venueIds,
    ),
  };
}

/// La edición. El backend no admite la descripción al editar y ignora los `null`, así que los límites de jugadores, ya
/// puestos, no se pueden borrar; `isPublic` viaja siempre porque un evento solo vuelve a ser privado con un `false` explícito.
Map<String, dynamic> buildUpdateEventRequest({
  required String name,
  required String eventFormatId,
  required EventStatus status,
  required DateTime startDate,
  required DateTime endDate,
  required int? minPlayers,
  required int? maxPlayers,
  required bool isPublic,
  required List<String>? venueIds,
}) {
  return {
    'name': name.trim(),
    ..._commonFields(
      eventFormatId,
      status,
      startDate,
      endDate,
      minPlayers,
      maxPlayers,
      isPublic,
      venueIds,
    ),
  };
}

Map<String, dynamic> _commonFields(
  String eventFormatId,
  EventStatus status,
  DateTime startDate,
  DateTime endDate,
  int? minPlayers,
  int? maxPlayers,
  bool isPublic,
  List<String>? venueIds,
) => {
  EventFormField.status: status.apiValue,
  EventFormField.startDate: DateFormatters.apiDate(startDate),
  EventFormField.endDate: DateFormatters.apiDate(endDate),
  EventFormField.minPlayers: minPlayers,
  EventFormField.maxPlayers: maxPlayers,
  EventFormField.eventFormat: eventFormatId,
  EventFormField.isPublic: isPublic,
  ..._optionalVenueFields(venueIds),
};

Map<String, dynamic> _optionalVenueFields(List<String>? venueIds) =>
    venueIds == null ? const {} : {EventFormField.venues: venueIds};
