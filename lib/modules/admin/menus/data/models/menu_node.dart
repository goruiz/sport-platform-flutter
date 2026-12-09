import 'package:sport_platform/core/network/json_reader.dart';

/// Una opción del menú de la plataforma tal como la entrega `GET /menu`: el árbol completo, con las ocultas, no el del
/// usuario en sesión (ese lo carga el inicio). Una opción sin `url` es un **grupo**: solo contiene otras y no abre nada.
class MenuNode {
  final String id;
  final String name;
  final String? description;
  final String? idParentMenu;
  final int order;

  /// Null en un grupo.
  final String? url;

  /// El nombre del icono de CoreUI (`cilSoccer`…) o uno de los de la app móvil (`home`…).
  final String? icon;

  /// Falso en una opción que el propietario ocultó: nadie la ve, ni tampoco lo que tiene dentro.
  final bool isActive;

  /// Dónde pone la app móvil la opción en su barra inferior (0 o ninguno: queda en las acciones rápidas).
  final int? navOrder;
  final String? translationKey;
  final String? descriptionTranslationKey;

  /// Una pantalla del propietario: solo su rol la ve, y siempre.
  final bool ownerOnly;

  /// Una pantalla que la plataforma necesita (las que gestionan el menú): no se puede eliminar, ocultar ni cambiar su `url`.
  final bool system;
  final List<MenuNode> submenus;

  const MenuNode({
    required this.id,
    required this.name,
    this.description,
    this.idParentMenu,
    this.order = 0,
    this.url,
    this.icon,
    this.isActive = true,
    this.navOrder,
    this.translationKey,
    this.descriptionTranslationKey,
    this.ownerOnly = false,
    this.system = false,
    this.submenus = const [],
  });

  factory MenuNode.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'opción del menú');
    return MenuNode(
      id: reader.requiredString('id'),
      name: reader.textOrEmpty('name'),
      description: reader.optionalString('description'),
      idParentMenu: reader.optionalString('idParentMenu'),
      order: reader.optionalInt('order') ?? 0,
      url: _blankToNull(reader.optionalString('url')),
      icon: reader.optionalString('icon'),
      // Una opción es visible salvo que el backend diga lo contrario.
      isActive: json['isActive'] != false,
      navOrder: reader.optionalInt('navOrder'),
      translationKey: reader.optionalString('translationKey'),
      descriptionTranslationKey: reader.optionalString('descriptionTranslationKey'),
      ownerOnly: reader.flag('ownerOnly'),
      system: reader.flag('system'),
      submenus: reader.list('submenus', MenuNode.fromJson),
    );
  }

  /// Un grupo es una opción sin dirección: solo contiene otras.
  bool get isGroup => url == null;

  static String? _blankToNull(String? text) => (text == null || text.trim().isEmpty) ? null : text;
}
