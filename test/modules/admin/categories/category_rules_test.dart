import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/categories/data/models/category_model.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_gender_rule.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_list_rules.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_rules.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

void main() {
  const juvenil = CategoryModel(id: 'c1', name: 'Juvenil', gender: CategoryGenderRule.male, minAge: 15, maxAge: 18);

  group('lo que pide una categoría', () {
    test('dice el género y el rango de edades, en ese orden', () {
      final parts = listCategoryRequirements(juvenil);
      expect(parts.length, 2);
      expect(parts.first.key, CategoryGenderRule.male.translationKey);
      expect(parts.last.args, {'min': '15', 'max': '18'});
    });

    test('una edad de 0 o ausente no limita nada', () {
      const free = CategoryModel(id: 'c2', name: 'Libre', minAge: 0, maxAge: null);
      expect(listCategoryRequirements(free), isEmpty);
    });

    test('con solo un límite dice «desde» o «hasta»', () {
      const from = CategoryModel(id: 'c3', name: 'Veteranos', minAge: 35);
      const until = CategoryModel(id: 'c4', name: 'Infantil', maxAge: 12);
      expect(listCategoryRequirements(from).single.args, {'min': '35'});
      expect(listCategoryRequirements(until).single.args, {'max': '12'});
    });

    test('reconoce el rango invertido solo si las dos edades están puestas', () {
      expect(isAgeRangeInverted(18, 15), isTrue);
      expect(isAgeRangeInverted(15, 18), isFalse);
      expect(isAgeRangeInverted(18, null), isFalse);
      expect(isAgeRangeInverted(18, 0), isFalse);
    });
  });

  group('lo que se envía al backend', () {
    test('siempre trae las tres reglas: una vacía va como ANY y 0', () {
      final request = buildCategoryRequest(name: '  Libre ', description: ' ', gender: CategoryGenderRule.any, minAge: null, maxAge: null);
      expect(request, {'name': 'Libre', 'description': '', 'gender': 'ANY', 'minAge': 0, 'maxAge': 0});
    });
  });

  group('la lista', () {
    test('busca sin importar tildes ni mayúsculas y ordena por nombre', () {
      const veteranos = CategoryModel(id: 'c5', name: 'Veteranos', description: 'Más de 35');
      const amateur = CategoryModel(id: 'c6', name: 'Álamos');
      expect(filterCategories([veteranos, amateur], '').map((c) => c.name), ['Álamos', 'Veteranos']);
      expect(filterCategories([veteranos, amateur], 'alamos').map((c) => c.name), ['Álamos']);
      expect(filterCategories([veteranos, amateur], 'MAS DE').map((c) => c.name), ['Veteranos']);
    });

    test('cuenta los equipos de cada categoría y pone los activos primero', () {
      const teams = [
        TeamModel(id: 't1', name: 'Zorros', categoryId: 'c1', status: 'ACTIVE'),
        TeamModel(id: 't2', name: 'Águilas', categoryId: 'c1', status: 'INACTIVE'),
        TeamModel(id: 't3', name: 'Lobos', categoryId: 'c1', status: 'ACTIVE'),
        TeamModel(id: 't4', name: 'Sin categoría'),
      ];
      expect(countTeamsByCategory(teams), {'c1': 3});
      expect(teamsOfCategory(teams, 'c1').map((t) => t.name), ['Lobos', 'Zorros', 'Águilas']);
    });
  });
}
