import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_organization_count_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_organization_browse.dart';

void main() {
  const names = {'org-norte': 'Liga Norte', 'org-sur': 'Liga Sur', 'org-nueva': 'Álamo FC'};

  group('buildOrganizationChoices', () {
    const counts = [
      UserOrganizationCountModel(organizationId: null, accounts: 2),
      UserOrganizationCountModel(organizationId: 'org-sur', accounts: 7),
      UserOrganizationCountModel(organizationId: 'org-norte', accounts: 4),
    ];

    test('sin búsqueda sale una tarjeta por organización, también la que aún no tiene cuentas', () {
      final choices = buildOrganizationChoices(counts: counts, organizationNames: names, isSearching: false);

      expect([for (final choice in choices) (choice.organizationId, choice.accounts)], [
        ('org-nueva', 0),
        ('org-norte', 4),
        ('org-sur', 7),
        (null, 2),
      ]);
    });

    test('con búsqueda solo salen las organizaciones con alguna coincidencia', () {
      final choices = buildOrganizationChoices(
        counts: const [UserOrganizationCountModel(organizationId: 'org-norte', accounts: 1)],
        organizationNames: names,
        isSearching: true,
      );

      expect([for (final choice in choices) choice.organizationId], ['org-norte']);
    });

    test('una organización sin nombre legible va después de las nombradas y antes de las cuentas del propietario', () {
      final choices = buildOrganizationChoices(
        counts: const [
          UserOrganizationCountModel(organizationId: null, accounts: 1),
          UserOrganizationCountModel(organizationId: 'org-desconocida', accounts: 3),
          UserOrganizationCountModel(organizationId: 'org-norte', accounts: 2),
        ],
        organizationNames: const {'org-norte': 'Liga Norte'},
        isSearching: true,
      );

      expect([for (final choice in choices) choice.organizationId], ['org-norte', 'org-desconocida', null]);
      expect(choices[1].hasName, isFalse);
      expect(choices.last.isPlatformOwners, isTrue);
    });

    test('sin organizaciones ni cuentas no hay tarjetas', () {
      expect(buildOrganizationChoices(counts: const [], organizationNames: const {}, isSearching: false), isEmpty);
    });
  });

  group('UserOrganizationSelection', () {
    test('viaja el id de la organización o PLATFORM para las cuentas del propietario', () {
      expect(const UserOrganizationSelection('org-norte').param, 'org-norte');
      expect(const UserOrganizationSelection(null).param, platformOrganizationParam);
    });

    test('dos elecciones de la misma organización son iguales', () {
      expect(const UserOrganizationSelection('a'), const UserOrganizationSelection('a'));
      expect(const UserOrganizationSelection(null), isNot(const UserOrganizationSelection('a')));
    });
  });

  group('buildUserBrowseSteps', () {
    test('antes de entrar solo está la raíz, que es donde se está', () {
      final steps = buildUserBrowseSteps(rootLabel: 'Todas', selection: null, selectionLabel: '');

      expect(steps.length, 1);
      expect(steps.single.isCurrent, isTrue);
      expect(steps.single.selection, isNull);
    });

    test('al entrar se suma la organización, que pasa a ser el eslabón actual', () {
      final steps = buildUserBrowseSteps(rootLabel: 'Todas', selection: const UserOrganizationSelection('org-norte'), selectionLabel: 'Liga Norte');

      expect([for (final step in steps) (step.label, step.isCurrent)], [('Todas', false), ('Liga Norte', true)]);
      expect(steps.last.selection, const UserOrganizationSelection('org-norte'));
    });
  });
}
