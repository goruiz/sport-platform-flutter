import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_quick_access.dart';

void main() {
  const events = MenuItemModel(id: 'e', name: 'Eventos', url: '/events');
  const users = MenuItemModel(id: 'u', name: 'Usuarios', url: '/users');
  const teams = MenuItemModel(id: 't', name: 'Equipos', url: '/teams');

  test('encuentra las pantallas dentro de sus grupos y las deja en el orden de la barra', () {
    final menu = [
      const MenuItemModel(id: 'g1', name: 'Usuarios y organizaciones', children: [users]),
      const MenuItemModel(id: 'g2', name: 'Competición', children: [events, teams]),
    ];

    expect(buildAdminQuickAccess(menu).map((item) => item.url), ['/events', '/users']);
  });

  test('una pantalla que el rol no recibe no sale en la barra', () {
    expect(buildAdminQuickAccess([events]).map((item) => item.url), ['/events']);
    expect(buildAdminQuickAccess(const []), isEmpty);
  });

  test('reconoce la dirección sin importar mayúsculas ni espacios', () {
    const loud = MenuItemModel(id: 'e', name: 'Eventos', url: ' /Events ');

    expect(buildAdminQuickAccess([loud]), [loud]);
  });
}
