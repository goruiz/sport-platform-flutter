import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/core/utils/name_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/assignable_role_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_rules.dart';
import 'package:sport_platform/modules/admin/users/presentation/providers/users_notifier.dart';
import 'package:sport_platform/shared/widgets/person_name_input.dart';

/// Los nombres de los campos tal como los reporta el backend en un 400, para ponerle el motivo bajo el campo correcto.
class _UserField {
  _UserField._();

  static const firstName = 'firstName';
  static const middleName = 'middleName';
  static const lastName = 'lastName';
  static const secondLastName = 'secondLastName';
  static const username = 'username';
  static const email = 'email';
  static const organizationId = 'organizationId';
}

/// El formulario de una cuenta (alta y edición), con sus roles y, para el propietario, su organización. Se cierra solo cuando
/// guarda y devuelve el [UserSaveResult]; si el backend rechaza algo lo explica bajo su campo o sobre los botones.
class UserFormSheet extends StatefulWidget {
  /// La cuenta que se edita; null para crear una.
  final AdminUserModel? user;
  final UsersNotifier notifier;

  const UserFormSheet({super.key, this.user, required this.notifier});

  /// Abre el formulario. Devuelve lo que guardó, o null si se cerró sin guardar.
  static Future<UserSaveResult?> show(BuildContext context, {AdminUserModel? user, required UsersNotifier notifier}) =>
      showAdminFormSheet<UserSaveResult>(context, builder: (_) => UserFormSheet(user: user, notifier: notifier));

  @override
  State<UserFormSheet> createState() => _UserFormSheetState();
}

class _UserFormSheetState extends State<UserFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _firstName = TextEditingController(text: widget.user?.firstName);
  late final _middleName = TextEditingController(text: widget.user?.middleName);
  late final _lastName = TextEditingController(text: widget.user?.lastName);
  late final _secondLastName = TextEditingController(text: widget.user?.secondLastName);
  late final _username = TextEditingController(text: widget.user?.username);
  late final _email = TextEditingController(text: widget.user?.email);

  /// Vacío = sin organización.
  /// Una cuenta nueva arranca en la organización en la que está el propietario, si está dentro de una.
  late String _organizationId = widget.user == null ? (widget.notifier.organizationForNewUser ?? '') : (widget.user!.organizationId ?? '');
  List<AssignableRoleModel> _roles = const [];
  List<RoleAssignmentModel> _currentAssignments = const [];
  Set<String> _selectedRoleIds = {};

  bool _isLoadingRoles = true;
  bool _rolesLoadFailed = false;
  bool _showRolesRequired = false;
  bool _isSaving = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = const {};

  bool get _isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  @override
  void dispose() {
    for (final controller in [_firstName, _middleName, _lastName, _secondLastName, _username, _email]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Los roles disponibles y, al editar, los que la cuenta ya tiene (para marcarlos y calcular la diferencia al guardar).
  Future<void> _loadRoles() async {
    try {
      final roles = await widget.notifier.ensureRolesLoaded();
      final user = widget.user;
      final assignments = user == null ? const <RoleAssignmentModel>[] : await widget.notifier.getAssignmentsOf(user);
      if (!mounted) return;
      setState(() {
        _roles = roles;
        _currentAssignments = assignments;
        _selectedRoleIds = user == null ? _initialRoleSelection(roles) : {for (final assignment in assignments) assignment.roleId};
      });
    } catch (error, stackTrace) {
      AppLogger.error('UserFormSheet._loadRoles', error, stackTrace);
      if (mounted) setState(() => _rolesLoadFailed = true);
    } finally {
      if (mounted) setState(() => _isLoadingRoles = false);
    }
  }

  Set<String> _initialRoleSelection(List<AssignableRoleModel> roles) {
    final roleId = initialRoleIdFor(widget.notifier.section, roles);
    return {?roleId};
  }

  bool get _organizationChoosable =>
      isOrganizationChoosable(viewerIsPlatformOwner: widget.notifier.isPlatformOwner, roles: _roles, selectedRoleIds: _selectedRoleIds);

  UserFormValues _readValues() => UserFormValues(
        firstName: _firstName.text,
        middleName: _middleName.text,
        lastName: _lastName.text,
        secondLastName: _secondLastName.text,
        username: _username.text,
        email: _email.text,
        organizationId: _organizationId,
      );

  Map<String, dynamic> _buildRequest() {
    final user = widget.user;
    final values = _readValues();
    if (user == null) return buildCreateUserRequest(values, organizationChoosable: _organizationChoosable);
    final move = isMovedToAnotherOrganization(user: user, organizationChoosable: _organizationChoosable, chosenOrganizationId: _organizationId);
    return buildUpdateUserRequest(values, moveToOrganization: move);
  }

  Future<void> _save() async {
    final fieldsAreValid = _formKey.currentState!.validate();
    final rolesAreValid = !_rolesLoadFailed && _selectedRoleIds.isNotEmpty;
    setState(() => _showRolesRequired = !rolesAreValid);
    if (!fieldsAreValid || !rolesAreValid) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });
    try {
      final result = await widget.notifier.saveUser(
        existing: widget.user,
        request: _buildRequest(),
        selectedRoleIds: _selectedRoleIds,
        currentAssignments: _currentAssignments,
      );
      if (mounted) Navigator.of(context).pop(result);
    } catch (error, stackTrace) {
      AppLogger.error('UserFormSheet._save', error, stackTrace);
      if (mounted) _explain(AdminFailure.of(error));
    }
  }

  /// Un campo que el backend rechazó lleva su motivo bajo él; uno que el formulario no tiene se lista sobre los botones con su
  /// nombre crudo, para que un rechazo nunca quede en un «no se pudo guardar» sin nada que hacer.
  void _explain(AdminFailure failure) {
    const knownFields = {
      _UserField.firstName,
      _UserField.middleName,
      _UserField.lastName,
      _UserField.secondLastName,
      _UserField.username,
      _UserField.email,
      _UserField.organizationId,
    };
    final fieldErrors = {for (final entry in failure.fieldCodes.entries) if (knownFields.contains(entry.key)) entry.key: entry.value};
    final otherReasons = [for (final entry in failure.fieldCodes.entries) if (!knownFields.contains(entry.key)) '${entry.key}: ${entry.value}'];
    setState(() {
      _isSaving = false;
      _fieldErrors = fieldErrors;
      _errorMessage = otherReasons.isNotEmpty ? otherReasons.join('\n') : (fieldErrors.isEmpty ? _describeUnattributed(failure) : null);
    });
  }

  /// Un correo o un usuario repetido es un 409 sin campo ni código: el estado basta para explicarlo en el idioma de la persona.
  String _describeUnattributed(AdminFailure failure) =>
      failure.isConflict ? LocaleKeys.admin_users_form_already_exists.tr() : describeFailure(failure, fallbackKey: LocaleKeys.admin_users_form_save_failed);

  String? _validateName(String? value, {required bool required}) {
    final issue = checkPersonName(value, required: required);
    if (issue != null) return issue.translationKey?.tr() ?? LocaleKeys.admin_common_required_field.tr();
    return _validateLength(value);
  }

  String? _validateLength(String? value) =>
      (value ?? '').length > UserLimits.textMaxLength ? LocaleKeys.admin_users_form_too_long.tr(namedArgs: {'max': '${UserLimits.textMaxLength}'}) : null;

  String? _validateRequiredText(String? value) =>
      (value == null || value.trim().isEmpty) ? LocaleKeys.admin_common_required_field.tr() : _validateLength(value);

  String? _validateEmail(String? value) {
    final required = _validateRequiredText(value);
    if (required != null) return required;
    return isEmailWellFormed(value!) ? null : LocaleKeys.admin_users_form_email_invalid.tr();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title: (_isEditing ? LocaleKeys.admin_users_form_edit_title : LocaleKeys.admin_users_form_create_title).tr(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onSave: _save,
        fields: [
          _nameField(_firstName, LocaleKeys.admin_users_form_first_name, _UserField.firstName, required: true),
          _nameField(_middleName, LocaleKeys.admin_users_form_middle_name, _UserField.middleName, required: false),
          _nameField(_lastName, LocaleKeys.admin_users_form_last_name, _UserField.lastName, required: true),
          _nameField(_secondLastName, LocaleKeys.admin_users_form_second_last_name, _UserField.secondLastName, required: false),
          _textField(_username, LocaleKeys.admin_users_form_username, _UserField.username, validator: _validateRequiredText),
          _textField(_email, LocaleKeys.admin_users_form_email, _UserField.email, validator: _validateEmail, keyboardType: TextInputType.emailAddress),
          if (_organizationChoosable) _buildOrganizationSection(),
          if (!_isEditing) _Notice(tone: StatusTone.info, text: LocaleKeys.admin_users_form_temporary_password_notice.tr()),
          _buildRolesSection(),
        ],
      ),
    );
  }

  Widget _nameField(TextEditingController controller, String labelKey, String fieldName, {required bool required}) {
    return _textField(
      controller,
      labelKey,
      fieldName,
      validator: (value) => _validateName(value, required: required),
      inputFormatters: personNameInputFormatters,
      capitalization: TextCapitalization.words,
    );
  }

  Widget _textField(
    TextEditingController controller,
    String labelKey,
    String fieldName, {
    required String? Function(String?) validator,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization capitalization = TextCapitalization.none,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      inputFormatters: inputFormatters,
      textCapitalization: capitalization,
      keyboardType: keyboardType,
      decoration: AppInputDecoration.standard(labelKey.tr()).copyWith(errorText: _fieldErrors[fieldName]),
    );
  }

  Widget _buildOrganizationSection() {
    final options = _organizationItemsFor(widget.notifier.organizationOptions);
    final warnsMissingOrganization = shouldWarnAdministratorWithoutOrganization(
      organizationChoosable: true,
      chosenOrganizationId: _organizationId,
      selectedRoleIds: _selectedRoleIds,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _organizationId,
          isExpanded: true,
          decoration: AppInputDecoration.standard(LocaleKeys.admin_users_form_organization.tr()).copyWith(errorText: _fieldErrors[_UserField.organizationId]),
          items: [
            if (isNoOrganizationOptionAvailable(widget.user))
              DropdownMenuItem(value: '', child: Text(LocaleKeys.admin_users_form_no_organization_option.tr(), overflow: TextOverflow.ellipsis)),
            for (final option in options) DropdownMenuItem(value: option.id, child: Text(option.name, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (value) => setState(() => _organizationId = value ?? ''),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          (_isEditing ? LocaleKeys.admin_users_form_organization_change_hint : LocaleKeys.admin_users_form_organization_hint).tr(),
          style: AppTextStyles.caption.copyWith(color: context.palette.ink3),
        ),
        if (warnsMissingOrganization) ...[
          const SizedBox(height: AppSpacing.sm),
          _Notice(tone: StatusTone.warn, text: LocaleKeys.admin_users_form_organization_required_warning.tr()),
        ],
      ],
    );
  }

  /// Las organizaciones del selector; si la de la cuenta no está entre ellas (no se pudo leer su nombre) se agrega sin
  /// nombre, porque un selector no puede arrancar en un valor que no ofrece.
  List<OrganizationOption> _organizationItemsFor(List<OrganizationOption> known) {
    final isUnknown = _organizationId.isNotEmpty && !known.any((option) => option.id == _organizationId);
    if (!isUnknown) return known;
    return [...known, OrganizationOption(id: _organizationId, name: LocaleKeys.admin_common_unnamed_organization.tr())];
  }

  Widget _buildRolesSection() {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.admin_users_form_roles_title.tr(), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
        if (_isLoadingRoles)
          const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: Center(child: CircularProgressIndicator()))
        else if (_rolesLoadFailed)
          _rolesMessage(LocaleKeys.admin_users_form_roles_load_error.tr(), color: palette.liveInk)
        else if (_roles.isEmpty)
          _rolesMessage(LocaleKeys.admin_users_form_roles_empty.tr(), color: palette.ink3)
        else
          for (final role in _roles) _buildRoleTile(role),
        if (_showRolesRequired && !_rolesLoadFailed) _rolesMessage(LocaleKeys.admin_users_form_roles_required.tr(), color: palette.liveInk),
      ],
    );
  }

  Widget _rolesMessage(String text, {required Color color}) =>
      Padding(padding: const EdgeInsets.only(top: AppSpacing.sm), child: Text(text, style: AppTextStyles.secondary.copyWith(color: color)));

  Widget _buildRoleTile(AssignableRoleModel role) {
    final description = role.description;
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: _selectedRoleIds.contains(role.id),
      title: Text(role.name),
      subtitle: description == null || description.isEmpty ? null : Text(description),
      onChanged: (checked) => setState(() {
        final next = {..._selectedRoleIds};
        checked == true ? next.add(role.id) : next.remove(role.id);
        _selectedRoleIds = next;
        _showRolesRequired = false;
      }),
    );
  }
}

/// Un aviso dentro del formulario: informativo (la contraseña temporal) o de atención (un administrador sin organización).
class _Notice extends StatelessWidget {
  final StatusTone tone;
  final String text;

  const _Notice({required this.tone, required this.text});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: palette.softOf(tone), borderRadius: BorderRadius.circular(AppRadius.compact)),
      child: Text(text, style: AppTextStyles.secondary.copyWith(color: palette.inkOf(tone))),
    );
  }
}
