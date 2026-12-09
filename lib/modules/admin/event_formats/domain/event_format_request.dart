import 'package:sport_platform/modules/admin/event_formats/domain/format_rules.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_structure.dart';

/// Los límites de lo que se escribe, repetidos del backend (`@Size`): si uno cambia, cambia el otro.
class EventFormatLimits {
  EventFormatLimits._();

  static const int nameMaxLength = 100;
  static const int descriptionMaxLength = 255;
}

/// Lo que el formulario envía. Las reglas que la estructura no usa van como `null` y el backend las borra. La descripción de un
/// alta vacía va como `null`; en una edición va como `''`, porque el update ignora los `null` y esa es la única forma de vaciarla.
Map<String, dynamic> buildEventFormatRequest({
  required String name,
  required String description,
  required FormatStructure structure,
  required CompleteFormatRules rules,
  required bool isCreate,
}) {
  final trimmedDescription = description.trim();
  return {
    'name': name.trim(),
    'description': isCreate && trimmedDescription.isEmpty ? null : trimmedDescription,
    'structure': structure.apiValue,
    ...rules.pickUsedBy(structure).toJson(),
  };
}
