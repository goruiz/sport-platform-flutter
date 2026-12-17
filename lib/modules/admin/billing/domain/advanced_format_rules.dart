import 'package:sport_platform/modules/events/shared/domain/enums/event_format_structure.dart';

/// Las estructuras que todo plan puede usar (liga y eliminación directa); las demás piden un plan que incluya los formatos
/// avanzados. Repite `EventFormatStructure.BASIC_STRUCTURES` del backend: si una cambia, cambia la otra.
const Set<EventFormatStructure> basicFormatStructures = {EventFormatStructure.roundRobin, EventFormatStructure.knockout};

/// Si elegir un formato de esta estructura necesita los formatos avanzados; un formato sin reglas (null) nunca los necesita.
bool isAdvancedFormatStructure(EventFormatStructure? structure) => structure != null && !basicFormatStructures.contains(structure);
