import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/modules/admin/roles/data/models/role_model.dart';
import 'package:sport_platform/modules/admin/roles/domain/role_limits.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';

/// El formulario de un rol (alta y renombrar): solo lleva el nombre, porque el backend no deja escribir la descripción.
/// Un nombre repetido es un 409 sin código ni campo, que se explica bajo el campo del nombre.
class RoleFormSheet extends StatefulWidget {
  /// El rol que se renombra; null para crear uno.
  final RoleModel? role;
  final Future<void> Function(String name) onSave;

  const RoleFormSheet({super.key, this.role, required this.onSave});

  /// Abre el formulario. Devuelve true si se guardó.
  static Future<bool> show(BuildContext context, {RoleModel? role, required Future<void> Function(String name) onSave}) async {
    final saved = await showAdminFormSheet<bool>(context, builder: (_) => RoleFormSheet(role: role, onSave: onSave));
    return saved == true;
  }

  @override
  State<RoleFormSheet> createState() => _RoleFormSheetState();
}

class _RoleFormSheetState extends State<RoleFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.role?.name);

  bool _isSaving = false;
  String? _errorMessage;
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _nameError = null;
    });
    try {
      await widget.onSave(_name.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _explain(AdminFailure.of(error));
    }
  }

  void _explain(AdminFailure failure) {
    final isNameTaken = failure.isConflict;
    setState(() {
      _isSaving = false;
      _nameError = isNameTaken ? LocaleKeys.admin_roles_errors_name_exists.tr() : null;
      _errorMessage = isNameTaken ? null : describeFailure(failure, fallbackKey: LocaleKeys.admin_common_save_error);
    });
  }

  String? _requiredName(String? value) =>
      (value == null || value.trim().isEmpty) ? LocaleKeys.admin_common_required_field.tr() : null;

  @override
  Widget build(BuildContext context) {
    context.locale;
    final isEditing = widget.role != null;
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title: isEditing ? LocaleKeys.admin_roles_form_edit_title.tr() : LocaleKeys.admin_roles_form_create_title.tr(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onSave: _save,
        fields: [
          TextFormField(
            controller: _name,
            maxLength: RoleLimits.nameMaxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_common_name.tr())
                .copyWith(helperText: LocaleKeys.admin_roles_form_name_hint.tr(), helperMaxLines: 4, errorText: _nameError),
            validator: _requiredName,
          ),
        ],
      ),
    );
  }
}
