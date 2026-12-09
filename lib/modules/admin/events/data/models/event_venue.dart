import 'package:sport_platform/core/network/json_reader.dart';

/// Un complejo deportivo donde se puede jugar un evento, con cuántas canchas tiene: el calendario automático reparte los
/// partidos entre esas canchas.
class EventVenue {
  final String id;
  final String name;

  /// La dirección o referencia en texto.
  final String? location;

  /// La organización (administrador) dueña del complejo; null en los del propietario de la plataforma.
  final String? organizationId;
  final int courtCount;

  const EventVenue({required this.id, required this.name, this.location, this.organizationId, this.courtCount = 0});

  factory EventVenue.fromJson(Map<String, dynamic> json, {required int courtCount}) {
    final reader = JsonReader(json, resource: 'complejo');
    return EventVenue(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      location: reader.optionalString('location'),
      organizationId: reader.optionalString('organizationId'),
      courtCount: courtCount,
    );
  }
}
