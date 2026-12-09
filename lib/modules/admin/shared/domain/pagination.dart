/// Las filas de la página [pageIndex] (desde 0) de una lista que ya está completa en memoria: las listas que el backend no
/// pagina se cortan en el teléfono.
List<T> paginateItems<T>(List<T> items, {required int pageIndex, required int pageSize}) {
  final start = (pageIndex * pageSize).clamp(0, items.length);
  final end = (start + pageSize).clamp(0, items.length);
  return items.sublist(start, end);
}

/// La última página que existe (0 si no hay filas): si se borra la única fila de la última, la lista cae en la anterior en
/// vez de enseñar una página vacía.
int lastPageIndexOf(int totalItems, int pageSize) => totalItems <= 0 ? 0 : (totalItems - 1) ~/ pageSize;

/// [pageIndex] ajustada a una página que existe.
int clampPageIndex(int pageIndex, int totalItems, int pageSize) => pageIndex.clamp(0, lastPageIndexOf(totalItems, pageSize));
