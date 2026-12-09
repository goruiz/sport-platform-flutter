import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// El género que una categoría exige (`CategoryGender` del backend). [any] es «sin condición»: también es lo que se envía
/// para quitar una regla, porque el update del backend ignora los `null`.
enum CategoryGenderRule {
  any('ANY', LocaleKeys.admin_categories_gender_any),
  male('MALE', LocaleKeys.admin_categories_gender_male),
  female('FEMALE', LocaleKeys.admin_categories_gender_female);

  const CategoryGenderRule(this.apiValue, this.translationKey);

  final String apiValue;
  final String translationKey;

  /// Un valor ausente o desconocido (un backend anterior a las reglas) es «sin condición».
  static CategoryGenderRule fromApi(String? value) {
    for (final rule in values) {
      if (rule.apiValue == value) return rule;
    }
    return any;
  }
}
