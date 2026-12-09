import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/menus/data/models/menu_role_models.dart';
import 'package:sport_platform/modules/admin/role_menus/domain/menu_row.dart';
import 'package:sport_platform/modules/admin/role_menus/domain/role_menus_rules.dart';

void main() {
  const owner = MenuRoleOption(id: 'owner', name: 'Owner', platformOwner: true);
  const manager = MenuRoleOption(id: 'manager', name: 'Manager');
  const rows = [
    MenuRow(
      id: 'group',
      depth: 0,
      parentId: null,
      isGroup: true,
      isActive: true,
      name: 'Group',
    ),
    MenuRow(
      id: 'screen-a',
      depth: 1,
      parentId: 'group',
      isGroup: false,
      isActive: true,
      name: 'A',
    ),
    MenuRow(
      id: 'screen-b',
      depth: 1,
      parentId: 'group',
      isGroup: false,
      isActive: true,
      name: 'B',
      ownerOnly: true,
    ),
  ];

  test(
    'owner access is immutable and owner-only menus cannot be assigned to other roles',
    () {
      expect(buildSavedMenuIds(rows, owner, const []), {
        'group',
        'screen-a',
        'screen-b',
      });
      expect(
        buildRoleMenuEntries(rows, manager, {'screen-a'}).last.availability,
        MenuAvailability.notAvailable,
      );
      expect(selectAllMenus(rows, manager), {'screen-a'});
    },
  );

  test('group toggles change only available child screens', () {
    final selected = toggleGroupMenus({'screen-a'}, rows, manager, 'group');
    expect(selected, isEmpty);
    expect(toggleGroupMenus(selected, rows, manager, 'group'), {'screen-a'});
  });
}
