import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/roles/data/models/permission_model.dart';

/// Un permiso en la lista de la hoja de permisos de un rol: su nombre con las acciones de renombrarlo y quitarlo.
class PermissionTile extends StatelessWidget {
  final PermissionModel permission;
  final bool isDisabled;
  final VoidCallback onRename;
  final VoidCallback onRemove;

  const PermissionTile({super.key, required this.permission, required this.isDisabled, required this.onRename, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(child: Text(permission.name, style: AppTextStyles.body.copyWith(color: palette.ink, fontWeight: FontWeight.w600))),
        IconButton(
          tooltip: LocaleKeys.admin_roles_permissions_actions_rename.tr(),
          onPressed: isDisabled ? null : onRename,
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: LocaleKeys.admin_roles_permissions_actions_delete.tr(),
          onPressed: isDisabled ? null : onRemove,
          icon: Icon(Icons.delete_outline, color: isDisabled ? null : palette.liveInk),
        ),
      ],
    );
  }
}

/// La fila de un permiso mientras se renombra: el campo con el nombre, lo que tiene mal (si algo) y Guardar/Cancelar.
class PermissionRenameRow extends StatelessWidget {
  final TextEditingController controller;
  final String? problemText;
  final bool canSave;
  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const PermissionRenameRow({
    super.key,
    required this.controller,
    required this.problemText,
    required this.canSave,
    required this.isSaving,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => canSave ? onSave() : null,
          decoration: AppInputDecoration.standard(LocaleKeys.admin_roles_permissions_rename_label.tr()).copyWith(errorText: problemText),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: isSaving ? null : onCancel, child: Text(LocaleKeys.admin_common_cancel.tr())),
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              onPressed: canSave && !isSaving ? onSave : null,
              child: Text(LocaleKeys.admin_roles_permissions_actions_save.tr()),
            ),
          ],
        ),
      ],
    );
  }
}

/// La confirmación de quitar un permiso, en la propia fila: qué se quita y que las cuentas no cambian.
class PermissionRemoveConfirm extends StatelessWidget {
  final String permissionName;
  final bool isRemoving;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const PermissionRemoveConfirm({super.key, required this.permissionName, required this.isRemoving, required this.onConfirm, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(LocaleKeys.admin_roles_permissions_delete_confirm.tr(namedArgs: {'name': permissionName}), style: AppTextStyles.body.copyWith(color: palette.ink)),
        const SizedBox(height: AppSpacing.xs),
        Text(LocaleKeys.admin_roles_permissions_delete_warning.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: isRemoving ? null : onCancel, child: Text(LocaleKeys.admin_common_cancel.tr())),
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              onPressed: isRemoving ? null : onConfirm,
              style: FilledButton.styleFrom(backgroundColor: palette.live, foregroundColor: palette.onFill),
              child: Text(LocaleKeys.admin_roles_permissions_actions_delete.tr()),
            ),
          ],
        ),
      ],
    );
  }
}
