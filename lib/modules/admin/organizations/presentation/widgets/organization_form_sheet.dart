import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/modules/admin/organizations/data/models/organization_model.dart';
import 'package:sport_platform/modules/admin/organizations/domain/organization_error_code.dart';
import 'package:sport_platform/modules/admin/organizations/domain/organization_rules.dart';
import 'package:sport_platform/modules/admin/organizations/domain/organization_status.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';

/// El formulario de una organización (alta y edición). El estado solo se elige al editar: el alta no lo admite y el backend
/// deja la organización activa. Recibe lo que hace al guardar ([onSave], que lanza el error de la petición) y se cierra solo
/// cuando sale bien; si el backend rechaza algo lo explica bajo su campo o encima de los botones.
class OrganizationFormSheet extends StatefulWidget {
  /// La organización que se edita; null para crear una.
  final OrganizationModel? organization;

  final Future<void> Function(Map<String, dynamic> request) onSave;

  const OrganizationFormSheet({super.key, this.organization, required this.onSave});

  /// Abre el formulario. Devuelve true si se guardó.
  static Future<bool> show(BuildContext context, {OrganizationModel? organization, required Future<void> Function(Map<String, dynamic> request) onSave}) async {
    final saved = await showAdminFormSheet<bool>(context, builder: (_) => OrganizationFormSheet(organization: organization, onSave: onSave));
    return saved == true;
  }

  @override
  State<OrganizationFormSheet> createState() => _OrganizationFormSheetState();
}

class _OrganizationFormSheetState extends State<OrganizationFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.organization?.name);
  late final _description = TextEditingController(text: widget.organization?.description);

  /// Un estado que la plataforma no conoce no se puede casar con una opción: se deja para que la persona elija.
  late OrganizationStatus? _status = widget.organization == null ? OrganizationStatus.initial : OrganizationStatus.fromApi(widget.organization!.status);

  bool _isSaving = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = const {};

  bool get _isEditing => widget.organization != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });
    final request = _isEditing
        ? buildUpdateOrganizationRequest(name: _name.text, description: _description.text, status: _status!)
        : buildCreateOrganizationRequest(name: _name.text, description: _description.text);
    try {
      await widget.onSave(request);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _explain(AdminFailure.of(error));
    }
  }

  /// Un código que cada campo conoce va bajo ese campo; lo demás, sobre los botones.
  void _explain(AdminFailure failure) {
    final fieldErrors = <String, String>{};
    for (final entry in failure.fieldCodes.entries) {
      final known = OrganizationErrorCode.fromApi(entry.value);
      if (known != null) fieldErrors[entry.key] = known.translationKey.tr();
    }
    final knownMessage = failure.firstOf(OrganizationErrorCode.values, (code) => code.apiCode);
    setState(() {
      _isSaving = false;
      _fieldErrors = fieldErrors;
      _errorMessage = fieldErrors.isEmpty
          ? (knownMessage?.translationKey.tr() ?? describeFailure(failure, fallbackKey: LocaleKeys.admin_common_save_error))
          : null;
    });
  }

  String? _requiredText(String? value) =>
      (value == null || value.trim().isEmpty) ? LocaleKeys.admin_common_required_field.tr() : null;

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title: _isEditing ? LocaleKeys.admin_organizations_form_edit_title.tr() : LocaleKeys.admin_organizations_form_create_title.tr(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onSave: _save,
        fields: [
          TextFormField(
            controller: _name,
            maxLength: OrganizationLimits.nameMaxLength,
            textCapitalization: TextCapitalization.words,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_organizations_form_fields_name.tr()).copyWith(errorText: _fieldErrors['name']),
            validator: _requiredText,
          ),
          TextFormField(
            controller: _description,
            maxLength: OrganizationLimits.descriptionMaxLength,
            minLines: 1,
            maxLines: 3,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_organizations_form_fields_description.tr()).copyWith(errorText: _fieldErrors['description']),
          ),
          if (_isEditing) _buildStatusField(),
        ],
      ),
    );
  }

  Widget _buildStatusField() => DropdownButtonFormField<OrganizationStatus>(
        initialValue: _status,
        isExpanded: true,
        decoration: AppInputDecoration.standard(LocaleKeys.admin_organizations_form_fields_status.tr()).copyWith(
          helperText: LocaleKeys.admin_organizations_form_status_hint.tr(),
          helperMaxLines: 3,
          errorText: _fieldErrors['status'],
          errorMaxLines: 3,
        ),
        items: [for (final status in OrganizationStatus.values) DropdownMenuItem(value: status, child: Text(status.translationKey.tr()))],
        validator: (value) => value == null ? LocaleKeys.admin_common_required_field.tr() : null,
        onChanged: (status) => setState(() => _status = status),
      );
}
