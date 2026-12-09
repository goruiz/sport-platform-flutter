import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_format_structure.dart';

/// Un formato de evento (lo que el panel llama «tipo de evento»): cómo se juega. Aquí solo se elige; el catálogo se
/// gestiona en su propia pantalla.
class EventFormatOption {
  final String id;
  final String name;
  final String? description;

  /// Null en un formato anterior a las reglas, o con una estructura que esta versión de la app no conoce.
  final EventFormatStructure? structure;

  const EventFormatOption({required this.id, required this.name, this.description, this.structure});

  factory EventFormatOption.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'formato de evento');
    return EventFormatOption(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      description: reader.optionalString('description'),
      structure: EventFormatStructure.fromApi(reader.optionalString('structure')),
    );
  }
}
