import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_gender_rule.dart';

/// Una categoría de equipos (juvenil, veteranos…) con lo que pide a quien juega en ella.
class CategoryModel {
  final String id;
  final String name;
  final String? description;

  /// Null en lo del propietario de la plataforma (no tiene organización).
  final String? organizationId;
  final CategoryGenderRule gender;

  /// Edades en años cumplidos; null o 0 es «sin límite» (el backend trata igual las dos).
  final int? minAge;
  final int? maxAge;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.organizationId,
    this.gender = CategoryGenderRule.any,
    this.minAge,
    this.maxAge,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'categoría');
    return CategoryModel(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      description: reader.optionalString('description'),
      organizationId: reader.optionalString('organizationId'),
      gender: CategoryGenderRule.fromApi(reader.optionalString('gender')),
      minAge: reader.optionalInt('minAge'),
      maxAge: reader.optionalInt('maxAge'),
    );
  }
}
