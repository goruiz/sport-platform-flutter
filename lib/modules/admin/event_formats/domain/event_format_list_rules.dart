import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/event_formats/data/models/event_format_model.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';

/// Cuántos formatos caben en una página de la lista (el catálogo trae 31 de la plataforma más los de cada organización).
const int eventFormatsPageSize = 10;

/// Los formatos que coinciden con [query] (nombre y descripción, sin importar tildes ni mayúsculas), ordenados por nombre.
/// Siempre devuelve una lista nueva: ordenar no toca la original.
List<EventFormatModel> filterEventFormats(List<EventFormatModel> formats, String query) {
  final matching = formats.where((format) => matchesSearch(query, [format.name, format.description])).toList();
  matching.sort((a, b) => foldForComparison(a.name).compareTo(foldForComparison(b.name)));
  return matching;
}

/// Un formato de la plataforma (sin organización): lo usan todas las organizaciones y solo el propietario lo cambia.
bool isPlatformFormat(EventFormatModel format) => format.organizationId == null;

/// Si quien mira puede editarlo y borrarlo. Para un administrador de organización un formato de la plataforma es un 403 del
/// backend, así que no se le ofrece; el propietario puede con todos.
bool canManageFormat(EventFormatModel format, {required bool isPlatformOwner}) => isPlatformOwner || !isPlatformFormat(format);
