import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/models/user_entity.dart';

/// La clave del rótulo que dice con qué rol gestiona la persona: el propietario de la plataforma lo es por encima de ser
/// administrador, igual que en el backend.
String adminRoleLabelKey(UserEntity? user) =>
    user?.isPlatformOwner == true ? LocaleKeys.admin_home_role_owner : LocaleKeys.admin_home_role_admin;

/// Cómo se llama a la persona en el saludo y en el menú: su primer nombre, o el nombre completo si no lo tiene.
String adminDisplayName(UserEntity? user) {
  final firstName = user?.firstName?.trim();
  if (firstName != null && firstName.isNotEmpty) return firstName;
  return user?.fullName ?? '';
}
