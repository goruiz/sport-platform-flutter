import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';

final RegExp _digitsOrText = RegExp(r'\d+|\D+');

/// Por nombre, leyendo los números como números («Cancha 2» antes que «Cancha 10») y sin importar tildes ni mayúsculas.
int compareCourtsByName(ComplexCourtModel first, ComplexCourtModel second) => compareNamesNaturally(first.name, second.name);

int compareNamesNaturally(String first, String second) {
  final left = _chunksOf(first);
  final right = _chunksOf(second);
  for (var i = 0; i < left.length && i < right.length; i++) {
    final leftNumber = int.tryParse(left[i]);
    final rightNumber = int.tryParse(right[i]);
    final byChunk = leftNumber != null && rightNumber != null ? leftNumber.compareTo(rightNumber) : left[i].compareTo(right[i]);
    if (byChunk != 0) return byChunk;
  }
  return left.length.compareTo(right.length);
}

List<String> _chunksOf(String name) => _digitsOrText.allMatches(foldForComparison(name)).map((match) => match.group(0)!).toList();

/// Pone en la lista una cancha que el backend acaba de guardar: reemplaza la que ya está o la agrega.
List<ComplexCourtModel> upsertCourt(List<ComplexCourtModel> courts, ComplexCourtModel saved) {
  final isKnown = courts.any((court) => court.id == saved.id);
  return isKnown ? [for (final court in courts) court.id == saved.id ? saved : court] : [...courts, saved];
}

List<ComplexCourtModel> removeCourt(List<ComplexCourtModel> courts, String courtId) => courts.where((court) => court.id != courtId).toList();
