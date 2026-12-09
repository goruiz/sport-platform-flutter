import 'package:sport_platform/core/network/json_reader.dart';

/// Una categoría como la necesitan el formulario y el filtro de equipos (sus datos se gestionan en su propia pantalla).
class TeamCategoryOption {
  final String id;
  final String name;

  const TeamCategoryOption({required this.id, required this.name});

  factory TeamCategoryOption.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'categoría');
    return TeamCategoryOption(id: reader.requiredString('id'), name: reader.requiredString('name'));
  }
}
