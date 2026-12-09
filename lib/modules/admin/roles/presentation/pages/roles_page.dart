import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/roles/data/models/role_model.dart';
import 'package:sport_platform/modules/admin/roles/domain/role_rules.dart';
import 'package:sport_platform/modules/admin/roles/presentation/providers/roles_notifier.dart';
import 'package:sport_platform/modules/admin/roles/presentation/widgets/role_form_sheet.dart';
import 'package:sport_platform/modules/admin/roles/presentation/widgets/role_permissions_sheet.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Roles y permisos (`/roles`, solo el propietario): los roles que pueden tener las cuentas de la plataforma. Se crean,
/// renombran y eliminan aquí, y cada uno tiene sus permisos. Qué opciones del menú ve cada rol se decide en «Menú por rol».
class AdminRolesPage extends StatefulWidget {
  final MenuItemModel item;

  const AdminRolesPage({super.key, required this.item});

  @override
  State<AdminRolesPage> createState() => _AdminRolesPageState();
}

class _AdminRolesPageState extends State<AdminRolesPage> {
  final _notifier = RolesNotifier();

  @override
  void initState() {
    super.initState();
    _notifier.load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    var createdName = '';
    final saved = await RoleFormSheet.show(context, onSave: (name) async => createdName = (await _notifier.create(name)).name);
    // Un rol nuevo no ve ninguna opción hasta que se le den en «Menú por rol»: el aviso de «creado» lo explica.
    if (saved && mounted) AppSnackbar.success(context, LocaleKeys.admin_roles_messages_created.tr(namedArgs: {'name': createdName}));
  }

  Future<void> _rename(RoleModel role) async {
    final saved = await RoleFormSheet.show(context, role: role, onSave: (name) async => _notifier.rename(role.id, name));
    if (saved && mounted) AppSnackbar.success(context, LocaleKeys.admin_roles_messages_updated.tr(namedArgs: {'name': role.name}));
  }

  Future<void> _delete(RoleModel role) async {
    // El backend no revisa quién tiene el rol: la confirmación avisa del riesgo antes de eliminarlo.
    final confirmed = await confirmDeletion(context, name: role.name, warning: LocaleKeys.admin_roles_delete_warning.tr());
    if (!confirmed || !mounted) return;
    await runAdminAction(
      context,
      () => _notifier.delete(role.id),
      successMessage: LocaleKeys.admin_roles_messages_deleted.tr(namedArgs: {'name': role.name}),
      errorMessage: (AdminFailure failure) => describeFailure(failure, fallbackKey: LocaleKeys.admin_roles_errors_delete),
      errorFallbackKey: LocaleKeys.admin_roles_errors_delete,
    );
  }

  void _openPermissions(RoleModel role) => RolePermissionsSheet.show(context, role: role, notifier: _notifier);

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      floatingAction: FloatingActionButton(onPressed: _create, tooltip: LocaleKeys.admin_roles_create.tr(), child: const Icon(Icons.add)),
      body: ListenableBuilder(listenable: _notifier, builder: (_, _) => _buildBody()),
    );
  }

  Widget _buildBody() {
    final roles = _notifier.visibleRoles;
    final isFilteredEmpty = roles.isEmpty && _notifier.hasAnyRole;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
          child: AppSearchField(hint: LocaleKeys.admin_roles_search_hint.tr(), onChanged: _notifier.search),
        ),
        if (!_notifier.isLoading && !_notifier.arePermissionsAvailable && _notifier.errorKey == null) _buildPermissionsWarning(),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: roles.isEmpty,
            emptyState: isFilteredEmpty
                ? AdminAsyncBody.empty(icon: Icons.search_off, title: LocaleKeys.admin_common_no_results.tr(), subtitle: LocaleKeys.admin_common_no_results_hint.tr())
                : AdminAsyncBody.empty(
                    icon: Icons.badge_outlined,
                    title: LocaleKeys.admin_roles_empty_title.tr(),
                    subtitle: LocaleKeys.admin_roles_empty_subtitle.tr(),
                    onCreate: _create,
                    createLabel: LocaleKeys.admin_roles_create.tr(),
                  ),
            child: _buildList(roles),
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionsWarning() {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
      child: Text(LocaleKeys.admin_roles_errors_permissions_unavailable.tr(), style: AppTextStyles.caption.copyWith(color: palette.warnInk)),
    );
  }

  Widget _buildList(List<RoleModel> roles) {
    return RefreshIndicator(
      onRefresh: _notifier.load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom * 3),
        children: [
          _buildSubtitle(),
          for (final role in roles)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
              child: _buildRow(role),
            ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.md),
      child: Text(LocaleKeys.admin_roles_subtitle.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
    );
  }

  Widget _buildRow(RoleModel role) {
    final kind = roleKindOf(role, administratorRoleId: _notifier.administratorRoleId);
    final permissionCount = _notifier.permissionCounts?[role.id] ?? (_notifier.arePermissionsAvailable ? 0 : null);
    final createdAt = role.createdAt;
    final description = role.description;
    return AdminRowCard(
      title: role.name,
      details: [
        if (description != null && description.isNotEmpty) description,
        if (permissionCount != null) LocaleKeys.admin_roles_permissions_count.tr(namedArgs: {'count': '$permissionCount'}),
        if (createdAt != null) LocaleKeys.admin_roles_created_on.tr(namedArgs: {'date': DateFormat.yMMMd(context.locale.languageCode).format(createdAt)}),
        if (!kind.canBeDeleted) LocaleKeys.admin_roles_protected_hint.tr(),
      ],
      badges: [if (kind.badgeKey != null) StatusPill(label: kind.badgeKey!.tr(), tone: kind.badgeTone!)],
      onTap: () => _rename(role),
      actions: [
        AdminRowAction(icon: Icons.edit_outlined, label: LocaleKeys.admin_common_edit.tr(), onTap: () => _rename(role)),
        if (_notifier.arePermissionsAvailable)
          AdminRowAction(icon: Icons.key_outlined, label: LocaleKeys.admin_roles_permissions_action.tr(), onTap: () => _openPermissions(role)),
        // Los roles de la plataforma no se eliminan: la plataforma los necesita.
        if (kind.canBeDeleted) AdminRowAction(icon: Icons.delete_outline, label: LocaleKeys.admin_common_delete.tr(), isDestructive: true, onTap: () => _delete(role)),
      ],
    );
  }
}
