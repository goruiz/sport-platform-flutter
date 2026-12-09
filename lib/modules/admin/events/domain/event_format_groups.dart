import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_format_option.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_format_structure.dart';

/// Los formatos que comparten estructura (liga, eliminatoria…): elegir entre decenas de formatos es elegir primero una familia.
class EventFormatGroup {
  /// Null en el grupo de los formatos sin reglas.
  final EventFormatStructure? structure;
  final List<EventFormatOption> formats;

  const EventFormatGroup({required this.structure, required this.formats});
}

/// Los formatos agrupados por estructura, cada grupo (y lo que tiene dentro) por nombre y los sin reglas al final.
List<EventFormatGroup> groupEventFormatsByStructure(List<EventFormatOption> formats) {
  final sorted = [...formats]..sort((a, b) => foldForComparison(a.name).compareTo(foldForComparison(b.name)));
  final byStructure = <EventFormatStructure?, List<EventFormatOption>>{};
  for (final format in sorted) {
    byStructure.putIfAbsent(format.structure, () => []).add(format);
  }
  final groups = [for (final entry in byStructure.entries) EventFormatGroup(structure: entry.key, formats: entry.value)];
  groups.sort((a, b) => (a.structure == null ? 1 : 0) - (b.structure == null ? 1 : 0));
  return groups;
}
