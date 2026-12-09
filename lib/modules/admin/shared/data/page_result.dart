import 'package:sport_platform/core/network/json_reader.dart';

/// Una página de una lista que el backend pagina (`PageResponse`: usuarios, auditoría, disputas). `page` cuenta desde 0.
class PageResult<T> {
  final List<T> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  const PageResult({required this.content, required this.page, required this.size, required this.totalElements, required this.totalPages});

  factory PageResult.fromJson(Map<String, dynamic> json, T? Function(Map<String, dynamic> json) parseItem, {required String resource}) {
    final reader = JsonReader(json, resource: resource);
    return PageResult(
      content: reader.list('content', parseItem),
      page: reader.requiredInt('page'),
      size: reader.requiredInt('size'),
      totalElements: reader.requiredInt('totalElements'),
      totalPages: reader.requiredInt('totalPages'),
    );
  }

  bool get isEmpty => totalElements == 0;
  bool get hasPrevious => page > 0;
  bool get hasNext => page + 1 < totalPages;

  /// «Mostrando 21–40 de 1234»: el primero y el último de la página, contando desde 1.
  int get firstNumber => isEmpty ? 0 : page * size + 1;
  int get lastNumber => isEmpty ? 0 : page * size + content.length;
}
