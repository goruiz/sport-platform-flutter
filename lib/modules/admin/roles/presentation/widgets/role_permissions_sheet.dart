import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/roles/data/models/permission_model.dart';
import 'package:sport_platform/modules/admin/roles/data/models/role_model.dart';
import 'package:sport_platform/modules/admin/roles/domain/permission_rules.dart';
import 'package:sport_platform/modules/admin/roles/domain/role_limits.dart';
import 'package:sport_platform/modules/admin/roles/presentation/providers/roles_notifier.dart';
import 'package:sport_platform/modules/admin/roles/presentation/widgets/permission_tile.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Los permisos de un rol: el propietario escribe lo que el rol puede hacer, renombra los que ya hay y quita los que no
/// aplican. La lista vive en [RolesNotifier] (la pantalla necesita la cuenta de cada rol), así que la hoja le pide cada
/// cambio y se redibuja con lo que él guarda. Un permiso es una etiqueta: nada del backend lo consulta para autorizar, y la
/// hoja lo dice para no prometer lo que no hace.
class RolePermissionsSheet extends StatefulWidget {
  final RoleModel role;
  final RolesNotifier notifier;

  const RolePermissionsSheet({super.key, required this.role, required this.notifier});

  static Future<void> show(BuildContext context, {required RoleModel role, required RolesNotifier notifier}) =>
      showAdminFormSheet<void>(context, builder: (_) => RolePermissionsSheet(role: role, notifier: notifier));

  @override
  State<RolePermissionsSheet> createState() => _RolePermissionsSheetState();
}

class _RolePermissionsSheetState extends State<RolePermissionsSheet> {
  final _newName = TextEditingController();
  final _renameDraft = TextEditingController();

  /// El permiso que se está renombrando o que espera la confirmación de quitarlo (a lo sumo uno de los dos).
  String? _renamingId;
  String? _pendingRemovalId;
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void dispose() {
    _newName.dispose();
    _renameDraft.dispose();
    super.dispose();
  }

  List<PermissionModel> get _permissions => widget.notifier.permissionsOf(widget.role.id);

  /// Ejecuta un cambio de permisos: mientras dura los demás botones esperan y, si el backend lo rechaza, lo explica.
  Future<bool> _run(Future<void> Function() change, {required String fallbackKey}) async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      await change();
      return true;
    } catch (error, stackTrace) {
      AppLogger.error('RolePermissionsSheet._run', error, stackTrace);
      if (mounted) _errorMessage = describeFailure(AdminFailure.of(error), fallbackKey: fallbackKey);
      return false;
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _add() async {
    if (findPermissionNameProblem(_newName.text, _permissions) != null) return;
    final name = _newName.text.trim();
    final added = await _run(() => widget.notifier.addPermission(roleId: widget.role.id, name: name), fallbackKey: LocaleKeys.admin_roles_permissions_errors_add);
    if (added) _newName.clear();
  }

  void _startRename(PermissionModel permission) {
    setState(() {
      _renamingId = permission.id;
      _pendingRemovalId = null;
      _errorMessage = null;
      _renameDraft.text = permission.name;
    });
  }

  Future<void> _confirmRename() async {
    final id = _renamingId;
    if (id == null || findPermissionNameProblem(_renameDraft.text, _permissions, ignoredId: id) != null) return;
    final name = _renameDraft.text.trim();
    final renamed = await _run(() => widget.notifier.renamePermission(id, name), fallbackKey: LocaleKeys.admin_roles_permissions_errors_rename);
    if (renamed && mounted) setState(() => _renamingId = null);
  }

  Future<void> _confirmRemoval() async {
    final id = _pendingRemovalId;
    if (id == null) return;
    await _run(() => widget.notifier.removePermission(id), fallbackKey: LocaleKeys.admin_roles_permissions_errors_delete);
    if (mounted) setState(() => _pendingRemovalId = null);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ListenableBuilder(
      listenable: Listenable.merge([widget.notifier, _newName, _renameDraft]),
      builder: (_, _) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.snug, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            _buildTitle(),
            _buildHint(),
            const SizedBox(height: AppSpacing.lg),
            _buildAddRow(),
            if (_errorMessage != null) _buildError(),
            const SizedBox(height: AppSpacing.md),
            _buildList(),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(LocaleKeys.admin_roles_permissions_close.tr())),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Text(
              LocaleKeys.admin_roles_permissions_title.tr(namedArgs: {'name': widget.role.name}),
              style: AppTextStyles.sectionTitle.copyWith(color: palette.ink),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StatusPill(label: '${_permissions.length}', tone: StatusTone.mute),
        ],
      ),
    );
  }

  Widget _buildHint() {
    final palette = context.palette;
    return AppCard(
      accent: palette.info,
      child: Text(LocaleKeys.admin_roles_permissions_hint.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink)),
    );
  }

  Widget _buildAddRow() {
    final problem = findPermissionNameProblem(_newName.text, _permissions);
    // Un nombre en blanco no necesita palabras: el botón solo espera a que se escriba algo.
    final problemText = problem?.translationKey?.tr(namedArgs: {'max': '${_maxLength()}'});
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _newName,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _add(),
            decoration: AppInputDecoration.standard(LocaleKeys.admin_roles_permissions_add_label.tr())
                .copyWith(hintText: LocaleKeys.admin_roles_permissions_add_placeholder.tr(), errorText: problemText, errorMaxLines: 2),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        FilledButton(
          onPressed: problem == null && !_isBusy ? _add : null,
          child: Text(LocaleKeys.admin_roles_permissions_add_button.tr()),
        ),
      ],
    );
  }

  int _maxLength() => RoleLimits.permissionNameMaxLength;

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Text(_errorMessage!, style: AppTextStyles.secondary.copyWith(color: context.palette.liveInk)),
    );
  }

  Widget _buildList() {
    final permissions = _permissions;
    if (permissions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Text(
          LocaleKeys.admin_roles_permissions_empty.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.secondary.copyWith(color: context.palette.ink3),
        ),
      );
    }
    return Column(
      children: [
        for (final permission in permissions)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs), child: _buildTile(permission)),
          ),
      ],
    );
  }

  Widget _buildTile(PermissionModel permission) {
    if (_renamingId == permission.id) {
      final problem = findPermissionNameProblem(_renameDraft.text, _permissions, ignoredId: permission.id);
      return PermissionRenameRow(
        controller: _renameDraft,
        problemText: problem?.translationKey?.tr(namedArgs: {'max': '${_maxLength()}'}),
        canSave: problem == null,
        isSaving: _isBusy,
        onSave: _confirmRename,
        onCancel: () => setState(() => _renamingId = null),
      );
    }
    if (_pendingRemovalId == permission.id) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: PermissionRemoveConfirm(
          permissionName: permission.name,
          isRemoving: _isBusy,
          onConfirm: _confirmRemoval,
          onCancel: () => setState(() => _pendingRemovalId = null),
        ),
      );
    }
    return PermissionTile(
      permission: permission,
      isDisabled: _isBusy,
      onRename: () => _startRename(permission),
      onRemove: () => setState(() {
        _pendingRemovalId = permission.id;
        _renamingId = null;
        _errorMessage = null;
      }),
    );
  }
}
