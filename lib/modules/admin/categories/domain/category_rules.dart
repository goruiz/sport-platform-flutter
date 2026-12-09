import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/categories/data/models/category_model.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_gender_rule.dart';

/// Los límites de lo que se escribe, repetidos del backend (`@Size` y la edad máxima de una persona): si uno cambia, cambia
/// el otro.
class CategoryLimits {
  CategoryLimits._();

  static const int nameMaxLength = 100;
  static const int descriptionMaxLength = 255;
  static const int maxAgeYears = 120;
}

/// En el backend 0 (igual que una edad ausente) es «sin límite»: nadie tiene 0 años a efectos de una regla.
bool hasAgeLimit(int? age) => age != null && age > 0;

/// Un texto traducido con sus argumentos: la clave y lo que rellena sus `{}`.
class RequirementText {
  final String key;
  final Map<String, String> args;

  const RequirementText(this.key, [this.args = const {}]);
}

/// Lo que la categoría pide, en el orden en que se muestra (género y luego edades); vacío si no pide nada.
List<RequirementText> listCategoryRequirements(CategoryModel category) {
  final min = category.minAge;
  final max = category.maxAge;
  return [
    if (category.gender != CategoryGenderRule.any) RequirementText(category.gender.translationKey),
    if (hasAgeLimit(min) && hasAgeLimit(max))
      RequirementText(LocaleKeys.admin_categories_age_between, {'min': '$min', 'max': '$max'})
    else if (hasAgeLimit(min))
      RequirementText(LocaleKeys.admin_categories_age_from, {'min': '$min'})
    else if (hasAgeLimit(max))
      RequirementText(LocaleKeys.admin_categories_age_until, {'max': '$max'}),
  ];
}

/// Verdadero si la edad menor supera a la mayor y las dos están puestas (una vacía o 0 no limita nada).
bool isAgeRangeInverted(int? minAge, int? maxAge) => hasAgeLimit(minAge) && hasAgeLimit(maxAge) && maxAge! < minAge!;

/// Lo que el formulario envía. El update del backend ignora los `null`, así que **siempre** va todo: una regla se quita
/// enviando `ANY` y una edad de 0 (la descripción vacía va como `''`, no como `null`).
Map<String, dynamic> buildCategoryRequest({
  required String name,
  required String description,
  required CategoryGenderRule gender,
  required int? minAge,
  required int? maxAge,
}) =>
    {
      'name': name.trim(),
      'description': description.trim(),
      'gender': gender.apiValue,
      'minAge': minAge ?? 0,
      'maxAge': maxAge ?? 0,
    };
