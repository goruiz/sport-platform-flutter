import 'package:sport_platform/core/utils/text_folding.dart';

/// Verdadero si [query] está vacía o aparece en alguno de los [fields], sin importar mayúsculas ni tildes.
bool matchesSearch(String query, Iterable<String?> fields) {
  final wanted = foldForComparison(query.trim());
  if (wanted.isEmpty) return true;
  return fields.any((field) => field != null && foldForComparison(field).contains(wanted));
}
