import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/modules/module_registry.dart';
import 'package:sport_platform/core/modules/modules_setup.dart';
import 'package:sport_platform/core/modules/placeholder_tab.dart';
import 'package:sport_platform/core/models/user_entity.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/modules/admin/users/presentation/pages/admin_users_page.dart';
import 'package:sport_platform/modules/admin/organizations/presentation/pages/organizations_page.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserSession.clear();
    registerModules();
  });

  test(
    'an administrator menu URL opens its registered management screen',
    () async {
      await UserSession.update(const UserEntity(id: 'admin', isAdmin: true));

      final screen = ModuleRegistry.buildTab(_menuItem('/users'));

      expect(screen, isA<AdminUsersPage>());
    },
  );

  test(
    'a player does not receive an administrator screen for the same URL',
    () {
      final screen = ModuleRegistry.buildTab(_menuItem('/users'));

      expect(screen, isA<PlaceholderTab>());
    },
  );

  test(
    'platform-owner screens are unavailable to organization administrators',
    () async {
      await UserSession.update(const UserEntity(id: 'admin', isAdmin: true));

      expect(
        ModuleRegistry.buildTab(_menuItem('/organizations')),
        isA<PlaceholderTab>(),
      );
    },
  );

  test('the platform owner receives owner-only screens', () async {
    await UserSession.update(
      const UserEntity(id: 'owner', isAdmin: true, isPlatformOwner: true),
    );

    expect(
      ModuleRegistry.buildTab(_menuItem('/organizations')),
      isA<OrganizationsPage>(),
    );
  });
}

MenuItemModel _menuItem(String url) =>
    MenuItemModel(id: 'menu-item', name: 'Users', url: url);
