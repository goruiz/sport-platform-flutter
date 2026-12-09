import 'package:sport_platform/modules/admin/menus/data/models/menu_node.dart';

/// Una línea del menú tal como la lista la pinta: el árbol aplanado, con cuánto cuelga cada opción de su padre.
class MenuRow {
  final String id;
  final int depth;
  final String? parentId;

  /// Un grupo (sin `url`) solo contiene otras opciones: no tiene interruptor propio, sigue a lo que hay dentro.
  final bool isGroup;

  /// Falso en una opción que el propietario ocultó del menú.
  final bool isActive;
  final String name;
  final String? description;
  final String? translationKey;
  final String? descriptionTranslationKey;
  final String? icon;
  final bool ownerOnly;

  const MenuRow({
    required this.id,
    required this.depth,
    required this.parentId,
    required this.isGroup,
    required this.isActive,
    required this.name,
    this.description,
    this.translationKey,
    this.descriptionTranslationKey,
    this.icon,
    this.ownerOnly = false,
  });
}

/// El árbol del menú como una lista en el orden en que se muestra: cada opción justo antes de lo que contiene.
List<MenuRow> flattenMenuTree(List<MenuNode> nodes, {int depth = 0, String? parentId}) {
  return [
    for (final node in nodes) ...[
      MenuRow(
        id: node.id,
        depth: depth,
        parentId: parentId,
        isGroup: node.isGroup,
        isActive: node.isActive,
        name: node.name,
        description: node.description,
        translationKey: node.translationKey,
        descriptionTranslationKey: node.descriptionTranslationKey,
        icon: node.icon,
        ownerOnly: node.ownerOnly,
      ),
      ...flattenMenuTree(node.submenus, depth: depth + 1, parentId: node.id),
    ],
  ];
}
