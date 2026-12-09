import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/modules/admin/menus/data/datasource/menus_service.dart';
import 'package:sport_platform/modules/admin/menus/data/models/menu_node.dart';
import 'package:sport_platform/modules/admin/menus/data/models/menu_role_models.dart';
import 'package:sport_platform/modules/admin/role_menus/data/datasource/role_menus_service.dart';
import 'package:sport_platform/modules/admin/role_menus/domain/menu_row.dart';
import 'package:sport_platform/modules/admin/role_menus/domain/role_menus_error_code.dart';
import 'package:sport_platform/modules/admin/role_menus/domain/role_menus_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';

class RoleMenusPage extends StatefulWidget {
  final MenuItemModel item;

  const RoleMenusPage({super.key, required this.item});

  @override
  State<RoleMenusPage> createState() => _RoleMenusPageState();
}

class _RoleMenusPageState extends State<RoleMenusPage> {
  final _menusService = MenusService();
  final _roleMenusService = RoleMenusService();
  List<MenuRoleOption> _roles = const [];
  List<MenuRow> _rows = const [];
  List<MenuRoleAssignment> _assignments = const [];
  MenuRoleOption? _selectedRole;
  Set<String> _selectedIds = {};
  bool _isLoading = true;
  bool _isSaving = false;
  AdminFailure? _loadFailure;
  String? _saveErrorKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadFailure = null;
      _saveErrorKey = null;
    });
    try {
      final results = await Future.wait<Object>([
        _menusService.getTree(),
        _menusService.getRoles(),
        _menusService.getAssignments(),
      ]);
      final roles = sortRolesByRank(results[1] as List<MenuRoleOption>);
      final rows = flattenMenuTree(results[0] as List<MenuNode>);
      final assignments = results[2] as List<MenuRoleAssignment>;
      final nextRole = roles.firstWhere(
        (role) => role.id == _selectedRole?.id,
        orElse: () => roles.isEmpty
            ? const MenuRoleOption(id: '', name: '')
            : roles.first,
      );
      if (!mounted) return;
      setState(() {
        _roles = roles;
        _rows = rows;
        _assignments = assignments;
        _selectedRole = roles.isEmpty ? null : nextRole;
        _selectedIds = roles.isEmpty
            ? {}
            : buildSavedMenuIds(rows, nextRole, assignments);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadFailure = AdminFailure.of(error);
        _isLoading = false;
      });
    }
  }

  void _selectRole(MenuRoleOption role) {
    setState(() {
      _selectedRole = role;
      _selectedIds = buildSavedMenuIds(_rows, role, _assignments);
      _saveErrorKey = null;
    });
  }

  void _toggleEntry(RoleMenuEntry entry) {
    final role = _selectedRole;
    if (role == null || entry.isLocked) return;
    setState(() {
      _selectedIds = entry.row.isGroup
          ? toggleGroupMenus(_selectedIds, _rows, role, entry.row.id)
          : toggleMenuId(_selectedIds, entry.row.id);
      _saveErrorKey = null;
    });
  }

  Future<void> _save() async {
    final role = _selectedRole;
    if (role == null || _isSaving || !hasUnsavedChanges) return;
    setState(() {
      _isSaving = true;
      _saveErrorKey = null;
    });
    try {
      final saved = await _roleMenusService.saveRoleMenus(
        roleId: role.id,
        menuIds: _selectedIds.toList(),
      );
      if (!mounted) return;
      setState(() {
        _assignments = replaceRoleAssignments(_assignments, role.id, saved);
        _selectedIds = buildSavedMenuIds(_rows, role, _assignments);
        _isSaving = false;
      });
      if (mounted) {
        AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
      }
    } catch (error) {
      if (!mounted) return;
      final failure = AdminFailure.of(error);
      final code = failure.firstOf(
        RoleMenusErrorCode.values,
        (value) => value.apiCode,
      );
      setState(() {
        _saveErrorKey =
            code?.translationKey ??
            (failure.isUnreachable
                ? LocaleKeys.admin_common_no_connection
                : failure.isForbidden
                ? LocaleKeys.admin_common_forbidden
                : LocaleKeys.admin_common_save_error);
        _isSaving = false;
      });
    }
  }

  bool get hasUnsavedChanges {
    final role = _selectedRole;
    if (role == null) return false;
    final saved = buildSavedMenuIds(_rows, role, _assignments);
    return !haveSameMenus(saved, _selectedIds);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      headerAction: IconButton(
        tooltip: LocaleKeys.admin_common_retry.tr(),
        onPressed: _isLoading ? null : _load,
        icon: const Icon(Icons.refresh),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() => AdminAsyncBody(
    isLoading: _isLoading,
    errorMessage: _loadFailure == null
        ? null
        : describeFailure(
            _loadFailure!,
            fallbackKey: LocaleKeys.admin_common_load_error,
          ),
    onRetry: _load,
    isEmpty: _roles.isEmpty,
    emptyState: AdminAsyncBody.empty(
      icon: Icons.admin_panel_settings_outlined,
      title: LocaleKeys.admin_common_no_results.tr(),
      subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
    ),
    child: _selectedRole == null ? const SizedBox.shrink() : _buildEditor(),
  );

  Widget _buildEditor() {
    final role = _selectedRole!;
    final entries = buildRoleMenuEntries(_rows, role, _selectedIds);
    final palette = context.palette;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InputDecorator(
                decoration: InputDecoration(
                  labelText: LocaleKeys.admin_common_name.tr(),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<MenuRoleOption>(
                    value: role,
                    items: [
                      for (final option in _roles)
                        DropdownMenuItem(
                          value: option,
                          child: Text(option.name),
                        ),
                    ],
                    onChanged: _isSaving
                        ? null
                        : (value) => value == null ? null : _selectRole(value),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () => setState(
                            () => _selectedIds = selectAllMenus(_rows, role),
                          ),
                    child: Text(LocaleKeys.admin_common_all.tr()),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: _isSaving || !hasUnsavedChanges ? null : _save,
                    icon: _isSaving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(LocaleKeys.admin_common_save.tr()),
                  ),
                ],
              ),
              if (_saveErrorKey != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _saveErrorKey!.tr(),
                  style: TextStyle(color: palette.liveInk),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? AdminAsyncBody.empty(
                  icon: Icons.menu_open,
                  title: LocaleKeys.admin_common_no_results.tr(),
                  subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    0,
                    AppSpacing.page,
                    AppSpacing.listBottom,
                  ),
                  children: [for (final entry in entries) _buildEntry(entry)],
                ),
        ),
      ],
    );
  }

  Widget _buildEntry(RoleMenuEntry entry) {
    final row = entry.row;
    final checked = entry.selection == GroupSelection.all
        ? true
        : entry.selection == GroupSelection.none
        ? false
        : null;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: row.depth * AppSpacing.lg),
      child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        tristate: row.isGroup,
        value: checked,
        onChanged: entry.isLocked || _isSaving
            ? null
            : (_) => _toggleEntry(entry),
        title: Text(row.name),
        subtitle: entry.lockHintKey == null
            ? null
            : Text(entry.lockHintKey!.tr()),
        secondary: Icon(
          row.isGroup ? Icons.folder_outlined : Icons.web_asset_outlined,
        ),
      ),
    );
  }
}
