import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/modules/home/domain/home_shortcuts.dart';

MenuItemModel _screen(String id, {String? url}) => MenuItemModel(id: id, name: id, url: url ?? '/$id');

MenuItemModel _group(String id, List<MenuItemModel> children) => MenuItemModel(id: id, name: id, children: children);

List<String?> _ids(List<HomeShortcut> shortcuts) => [for (final shortcut in shortcuts) shortcut.item?.id];

void main() {
  group('buildHomeShortcuts', () {
    test('las pantallas del menú van primero y después las invitaciones', () {
      final shortcuts = buildHomeShortcuts([_screen('complexes'), _screen('profile')], canJoinWithCode: false);

      expect(shortcuts.map((shortcut) => shortcut.kind), [HomeShortcutKind.menuItem, HomeShortcutKind.menuItem, HomeShortcutKind.invitations]);
      expect(_ids(shortcuts), ['complexes', 'profile', null]);
    });

    test('las pantallas de un grupo salen sueltas, sin el grupo', () {
      final shortcuts = buildHomeShortcuts(
        [
          _group('installations', [_screen('complexes'), _screen('courts')]),
          _screen('profile'),
        ],
        canJoinWithCode: false,
      );

      expect(_ids(shortcuts).whereType<String>(), ['complexes', 'courts', 'profile']);
    });

    test('un grupo vacío o una opción sin dirección no es un atajo', () {
      final shortcuts = buildHomeShortcuts(
        [_group('vacio', const []), const MenuItemModel(id: 'sin-url', name: 'Sin dirección'), _screen('profile', url: '')],
        canJoinWithCode: false,
      );

      expect(_ids(shortcuts).whereType<String>(), isEmpty);
      expect(shortcuts.single.kind, HomeShortcutKind.invitations);
    });

    test('«Unirme con un código» solo se ofrece a quien aún no tiene equipo', () {
      final withoutTeam = buildHomeShortcuts([_screen('complexes')], canJoinWithCode: true);
      final withTeam = buildHomeShortcuts([_screen('complexes')], canJoinWithCode: false);

      expect(withoutTeam.last.kind, HomeShortcutKind.joinWithCode);
      expect(withTeam.map((shortcut) => shortcut.kind), isNot(contains(HomeShortcutKind.joinWithCode)));
    });
  });

  group('layoutHomeShortcuts', () {
    List<HomeShortcut> shortcuts(int count) => [for (var i = 0; i < count; i++) HomeShortcut.menuItem(_screen('s$i'))];

    test('si todos caben en una fila, todos van a la vista y no hay «Más»', () {
      final layout = layoutHomeShortcuts(shortcuts(homeShortcutTilesPerRow));

      expect(layout.tiles, hasLength(homeShortcutTilesPerRow));
      expect(layout.hasMore, isFalse);
    });

    test('si no caben, uno menos a la vista y «Más» ocupa su lugar con la lista completa', () {
      final all = shortcuts(homeShortcutTilesPerRow + 3);
      final layout = layoutHomeShortcuts(all);

      expect(layout.tiles, hasLength(homeShortcutTilesPerRow - 1));
      expect(layout.hasMore, isTrue);
      expect(layout.all, all);
    });

    test('sin atajos no hay nada que mostrar', () {
      final layout = layoutHomeShortcuts(const []);

      expect(layout.tiles, isEmpty);
      expect(layout.hasMore, isFalse);
    });
  });
}
