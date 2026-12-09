import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/config/app_config.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/roles/data/datasource/role_permissions_service.dart';
import 'package:sport_platform/modules/admin/roles/data/datasource/roles_service.dart';
import 'package:sport_platform/modules/admin/roles/data/models/permission_model.dart';
import 'package:sport_platform/modules/admin/roles/data/models/role_model.dart';
import 'package:sport_platform/modules/admin/roles/domain/permission_rules.dart';
import 'package:sport_platform/modules/admin/roles/domain/role_rules.dart';

/// El estado de la pantalla de roles: la lista, la búsqueda, crear, renombrar y eliminar roles, y los permisos de cada uno.
/// Se crea en el `State` de la página. Los permisos viven aquí (y no en la hoja de permisos) porque la lista necesita contar
/// los de cada rol; así cada cambio se aplica a la lista sin volver a leerlo todo.
class RolesNotifier extends ChangeNotifier {
  final RolesService _roles;
  final RolePermissionsService _permissions;
  final String _administratorRoleId;

  RolesNotifier({RolesService? roles, RolePermissionsService? permissions, String? administratorRoleId})
      : _roles = roles ?? RolesService(),
        _permissions = permissions ?? RolePermissionsService(),
        _administratorRoleId = administratorRoleId ?? AppConfig.adminRoleId;

  List<RoleModel> _items = const [];

  /// Null cuando los permisos no se pudieron leer: los roles se listan igual, sin la cuenta y sin editar sus permisos.
  List<PermissionModel>? _allPermissions;
  String _query = '';
  bool _isLoading = true;
  String? _errorKey;

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;
  String get query => _query;
  bool get hasAnyRole => _items.isNotEmpty;
  String get administratorRoleId => _administratorRoleId;
  bool get arePermissionsAvailable => _allPermissions != null;

  /// Los roles que deja la búsqueda, en el orden de la lista.
  List<RoleModel> get visibleRoles => sortRolesByRank(filterRoles(_items, _query), administratorRoleId: _administratorRoleId);

  /// Cuántos permisos tiene cada rol; null si los permisos no se pudieron leer (mejor sin número que con un cero falso).
  Map<String, int>? get permissionCounts {
    final permissions = _allPermissions;
    return permissions == null ? null : countPermissionsByRoleId(permissions);
  }

  List<PermissionModel> permissionsOf(String roleId) => listPermissionsOfRole(_allPermissions ?? const [], roleId);

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      // Los permisos solo alimentan la cuenta y su hoja: sin ellos los roles se listan igual.
      final results = await Future.wait([_roles.getAll(), _readPermissions()]);
      _items = results[0] as List<RoleModel>;
      _allPermissions = results[1] as List<PermissionModel>?;
    } catch (error, stackTrace) {
      AppLogger.error('RolesNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_roles_errors_load;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<PermissionModel>?> _readPermissions() async {
    try {
      return await _permissions.getAll();
    } catch (error) {
      AppLogger.warning('RolesNotifier._readPermissions', error);
      return null;
    }
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  /// Los métodos de abajo lanzan el error de la petición: quien los llama (la hoja o la pantalla) lo explica.
  Future<RoleModel> create(String name) async {
    final created = await _roles.create(name);
    _items = [..._items, created];
    notifyListeners();
    return created;
  }

  Future<RoleModel> rename(String id, String name) async {
    final updated = await _roles.update(id, name);
    _items = [for (final item in _items) item.id == id ? updated : item];
    notifyListeners();
    return updated;
  }

  Future<void> delete(String id) async {
    await _roles.delete(id);
    _items = _items.where((item) => item.id != id).toList();
    notifyListeners();
  }

  Future<void> addPermission({required String roleId, required String name}) async {
    final created = await _permissions.create(name: name, roleId: roleId);
    _allPermissions = [...?_allPermissions, created];
    notifyListeners();
  }

  Future<void> renamePermission(String id, String name) async {
    final renamed = await _permissions.rename(id, name);
    _allPermissions = [for (final permission in _allPermissions ?? const <PermissionModel>[]) permission.id == id ? renamed : permission];
    notifyListeners();
  }

  Future<void> removePermission(String id) async {
    await _permissions.delete(id);
    _allPermissions = (_allPermissions ?? const <PermissionModel>[]).where((permission) => permission.id != id).toList();
    notifyListeners();
  }
}
