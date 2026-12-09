import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';
import 'package:sport_platform/modules/admin/shared/domain/pagination.dart';

void main() {
  group('agrupar por administrador', () {
    test('los de nombre conocido por nombre, luego los sin nombre y al final lo del propietario', () {
      final groups = groupByOrganization<(String, String?)>(
        items: const [('a', null), ('b', 'org-2'), ('c', 'org-1'), ('d', 'org-9')],
        organizationIdOf: (item) => item.$2,
        organizationNames: const {'org-1': 'Liga Norte', 'org-2': 'Álamos FC'},
      );
      expect(groups.map((g) => g.organizationName), ['Álamos FC', 'Liga Norte', null, null]);
      expect(groups.last.isPlatformOwners, isTrue);
      expect(groups[2].hasName, isFalse);
    });
  });

  group('paginar en el teléfono', () {
    test('corta la página pedida y cae en la última que existe', () {
      final items = List.generate(25, (i) => i);
      expect(paginateItems(items, pageIndex: 2, pageSize: 10), [20, 21, 22, 23, 24]);
      expect(paginateItems(items, pageIndex: 9, pageSize: 10), isEmpty);
      expect(lastPageIndexOf(25, 10), 2);
      expect(lastPageIndexOf(0, 10), 0);
      expect(clampPageIndex(5, 25, 10), 2);
    });
  });
}
