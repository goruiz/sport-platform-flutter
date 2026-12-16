import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_counts_model.dart';

/// El UUID del rol «Administrador»: es el mismo que `app.security.admin-role-id` del backend y que `adminRoleId` del panel
/// web, y los tres deben coincidir. Se puede cambiar sin tocar el código con `--dart-define=ADMIN_ROLE_ID=...`.
const String administratorRoleId = String.fromEnvironment(
  'ADMIN_ROLE_ID',
  defaultValue: '4fd36dd3-c40a-4063-9e88-fed84872564f',
);

/// El rol con el que arranca una cuenta nueva de una pestaña (el formulario lo deja marcado).
enum UserSectionRole { owner, administrator }

/// Una pestaña de la pantalla de usuarios, en el orden en que se muestran.
enum UserSection {
  owners(
    apiPath: 'owners',
    requiresPlatformOwner: true,
    splitsByOrganization: false,
    showsStatistics: false,
    initialRole: UserSectionRole.owner,
    labelKey: LocaleKeys.admin_users_sections_owners_label,
    descriptionKey: LocaleKeys.admin_users_sections_owners_description,
    createKey: LocaleKeys.admin_users_sections_owners_create,
    organizationCountKey: LocaleKeys.admin_users_sections_owners_per_organization,
    emptyKey: LocaleKeys.admin_users_sections_owners_empty,
    noMatchesKey: LocaleKeys.admin_users_sections_owners_no_matches,
  ),
  admins(
    apiPath: 'admins',
    requiresPlatformOwner: false,
    splitsByOrganization: true,
    showsStatistics: false,
    initialRole: UserSectionRole.administrator,
    labelKey: LocaleKeys.admin_users_sections_admins_label,
    descriptionKey: LocaleKeys.admin_users_sections_admins_description,
    createKey: LocaleKeys.admin_users_sections_admins_create,
    organizationCountKey: LocaleKeys.admin_users_sections_admins_per_organization,
    emptyKey: LocaleKeys.admin_users_sections_admins_empty,
    noMatchesKey: LocaleKeys.admin_users_sections_admins_no_matches,
  ),
  appUsers(
    apiPath: 'regular',
    requiresPlatformOwner: false,
    splitsByOrganization: true,
    showsStatistics: true,
    initialRole: null,
    labelKey: LocaleKeys.admin_users_sections_app_users_label,
    descriptionKey: LocaleKeys.admin_users_sections_app_users_description,
    createKey: LocaleKeys.admin_users_sections_app_users_create,
    organizationCountKey: LocaleKeys.admin_users_sections_app_users_per_organization,
    emptyKey: LocaleKeys.admin_users_sections_app_users_empty,
    noMatchesKey: LocaleKeys.admin_users_sections_app_users_no_matches,
  );

  const UserSection({
    required this.apiPath,
    required this.requiresPlatformOwner,
    required this.splitsByOrganization,
    required this.showsStatistics,
    required this.initialRole,
    required this.labelKey,
    required this.descriptionKey,
    required this.createKey,
    required this.organizationCountKey,
    required this.emptyKey,
    required this.noMatchesKey,
  });

  /// El último tramo de `/users/...` que lista las cuentas de esta pestaña.
  final String apiPath;

  /// Solo el propietario tiene esta pestaña: el backend se la niega a cualquier otro.
  final bool requiresPlatformOwner;

  /// El propietario puede leer esta pestaña separada por organización; la de propietarios no, porque esas cuentas no son de ninguna.
  final bool splitsByOrganization;

  /// Solo las cuentas de la app son jugadores, así que solo ellas tienen estadísticas.
  final bool showsStatistics;

  /// Null cuando una cuenta nueva de esta pestaña no arranca con ningún rol.
  final UserSectionRole? initialRole;
  final String labelKey;
  final String descriptionKey;
  final String createKey;

  /// La cifra de la tarjeta de una organización («Administradores: 3»); se rellena con `{count}`.
  final String organizationCountKey;
  final String emptyKey;

  /// Se rellena con `{term}`, la búsqueda.
  final String noMatchesKey;

  /// El número de esta pestaña dentro de los conteos del backend.
  int countIn(UserCountsModel counts) => switch (this) {
        UserSection.owners => counts.owners,
        UserSection.admins => counts.admins,
        UserSection.appUsers => counts.appUsers,
      };

  /// Las pestañas que tiene quien mira, en orden: la de propietarios solo existe para el propietario.
  static List<UserSection> availableTo({required bool isPlatformOwner}) =>
      [for (final section in values) if (!section.requiresPlatformOwner || isPlatformOwner) section];
}
