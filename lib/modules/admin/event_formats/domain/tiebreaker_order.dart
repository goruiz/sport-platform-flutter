import 'package:sport_platform/modules/admin/event_formats/domain/tiebreaker_criterion.dart';

/// Las reglas de la lista de desempates por prioridad. Ninguna modifica la lista que recibe: devuelven una nueva.

/// Los criterios que aún no están en la lista, en el orden en que los define la plataforma.
List<TiebreakerCriterion> listUnusedTiebreakers(List<TiebreakerCriterion> order) =>
    TiebreakerCriterion.values.where((criterion) => !order.contains(criterion)).toList();

/// Un criterio ya listado se queda donde está: el backend rechaza uno repetido.
List<TiebreakerCriterion> addTiebreaker(List<TiebreakerCriterion> order, TiebreakerCriterion criterion) =>
    order.contains(criterion) ? [...order] : [...order, criterion];

List<TiebreakerCriterion> removeTiebreaker(List<TiebreakerCriterion> order, TiebreakerCriterion criterion) =>
    order.where((listed) => listed != criterion).toList();

/// Intercambia el criterio con su vecino; en cualquier extremo de la lista (o si no está) nada cambia.
List<TiebreakerCriterion> moveTiebreaker(List<TiebreakerCriterion> order, TiebreakerCriterion criterion, TiebreakerMove move) {
  final currentIndex = order.indexOf(criterion);
  final targetIndex = currentIndex + move.offset;
  if (currentIndex < 0 || targetIndex < 0 || targetIndex >= order.length) return [...order];
  final moved = [...order];
  final neighbour = moved[targetIndex];
  moved[targetIndex] = moved[currentIndex];
  moved[currentIndex] = neighbour;
  return moved;
}

/// Verdadero si algún criterio se repite (el backend lo rechaza con `TIEBREAKERS_DUPLICATED`).
bool hasDuplicatedTiebreakers(List<TiebreakerCriterion> order) => order.toSet().length != order.length;
