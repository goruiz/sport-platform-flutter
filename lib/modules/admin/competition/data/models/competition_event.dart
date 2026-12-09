import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';

/// Un evento tal como lo leen las pantallas de solo lectura del administrador (Partidos, Rankings, Reportes y el resumen
/// del inicio): lo que necesitan para nombrarlo, ordenarlo y separarlo por administrador. Casi todo puede faltar.
class CompetitionEvent {
  final String id;
  final String? name;

  /// Null si el backend manda un estado que la plataforma no usa (es texto libre).
  final EventStatus? status;
  final DateTime? startDate;
  final DateTime? endDate;

  /// El nombre del formato con que se juega; null en un evento anterior a los formatos.
  final String? formatName;

  /// La organización que creó el evento; null en los del propietario de la plataforma.
  final String? organizationId;

  const CompetitionEvent({
    required this.id,
    this.name,
    this.status,
    this.startDate,
    this.endDate,
    this.formatName,
    this.organizationId,
  });

  factory CompetitionEvent.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'evento');
    return CompetitionEvent(
      id: reader.requiredString('id'),
      name: reader.optionalString('name'),
      status: EventStatus.fromApi(reader.optionalString('status')),
      startDate: reader.optionalDateTime('startDate'),
      endDate: reader.optionalDateTime('endDate'),
      formatName: reader.optionalObject('eventFormat')?.optionalString('name'),
      organizationId: reader.optionalString('organizationId'),
    );
  }
}
