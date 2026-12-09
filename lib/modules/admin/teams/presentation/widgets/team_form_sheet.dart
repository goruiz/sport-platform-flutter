import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_category_option.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_error_code.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_form_rules.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_status.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

class TeamFormSheet extends StatefulWidget {
  final TeamModel? team;
  final List<TeamCategoryOption> categories;
  final Future<void> Function(Map<String, dynamic> request) onSave;

  const TeamFormSheet({
    super.key,
    this.team,
    required this.categories,
    required this.onSave,
  });

  static Future<bool> show(
    BuildContext context, {
    TeamModel? team,
    required List<TeamCategoryOption> categories,
    required Future<void> Function(Map<String, dynamic> request) onSave,
  }) async {
    final saved = await showAdminFormSheet<bool>(
      context,
      builder: (_) => TeamFormSheet(
        team: team,
        categories: categories,
        onSave: onSave,
      ),
    );
    return saved == true;
  }

  @override
  State<TeamFormSheet> createState() => _TeamFormSheetState();
}

class _TeamFormSheetState extends State<TeamFormSheet> {
  static const _nameField = 'name';
  static const _logoField = 'logoUrl';
  static const _categoryField = 'categoryId';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _logo;
  String? _categoryId;
  late TeamStatus _status;
  bool _isSaving = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = const {};

  bool get _isEditing => widget.team != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.team?.name);
    _logo = TextEditingController(text: widget.team?.logoUrl);
    _status = TeamStatus.parse(widget.team?.status) ?? TeamStatus.active;
  }

  @override
  void dispose() {
    _name.dispose();
    _logo.dispose();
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
        ? buildTeamUpdateRequest(
            name: _name.text,
            logoUrl: _logo.text,
            categoryId: _categoryId ?? widget.team!.categoryId,
            status: _status,
          )
        : buildTeamCreateRequest(
            name: _name.text,
            logoUrl: _logo.text,
            categoryId: _categoryId,
          );
    try {
      await widget.onSave(request);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _explain(AdminFailure.of(error));
    }
  }

  void _explain(AdminFailure failure) {
    final fields = <String, String>{};
    for (final entry in failure.fieldCodes.entries) {
      if (entry.value == 'INVALID_URL') {
        fields[entry.key] = LocaleKeys.admin_teams_errors_invalid_url.tr();
      } else {
        final code = TeamErrorCode.values
            .where((candidate) => candidate.apiCode == entry.value)
            .firstOrNull;
        if (code != null) fields[entry.key] = code.translationKey.tr();
      }
    }
    final known = teamErrorKeyOf(failure);
    setState(() {
      _isSaving = false;
      _fieldErrors = fields;
      _errorMessage = fields.isEmpty
          ? (known?.tr() ??
                describeFailure(
                  failure,
                  fallbackKey: LocaleKeys.admin_common_save_error,
                ))
          : null;
    });
  }

  String? _requiredName(String? value) =>
      (value == null || value.trim().isEmpty)
      ? LocaleKeys.admin_common_required_field.tr()
      : null;

  String? _validLogo(String? value) => isHttpUrlOrEmpty(value ?? '')
      ? null
      : LocaleKeys.admin_teams_errors_invalid_url.tr();

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title: _isEditing
            ? LocaleKeys.admin_teams_form_edit_title.tr()
            : LocaleKeys.admin_teams_form_create_title.tr(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onSave: _save,
        fields: [
          TextFormField(
            controller: _name,
            maxLength: TeamLimits.nameMaxLength,
            textCapitalization: TextCapitalization.words,
            decoration: AppInputDecoration.standard(
              LocaleKeys.admin_common_name.tr(),
            ).copyWith(errorText: _fieldErrors[_nameField]),
            validator: _requiredName,
          ),
          TextFormField(
            controller: _logo,
            maxLength: TeamLimits.logoUrlMaxLength,
            keyboardType: TextInputType.url,
            decoration: AppInputDecoration.standard(
              LocaleKeys.admin_teams_form_logo.tr(),
            ).copyWith(
              hintText: LocaleKeys.admin_teams_form_logo_hint.tr(),
              errorText: _fieldErrors[_logoField],
            ),
            validator: _validLogo,
          ),
          if (widget.categories.isEmpty)
            Text(LocaleKeys.admin_teams_form_no_categories_hint.tr())
          else if (!_isEditing ||
              widget.team?.categoryId == null ||
              widget.categories.any(
                (category) => category.id == widget.team?.categoryId,
              ))
            DropdownButtonFormField<String?>(
              initialValue: _categoryId ?? widget.team?.categoryId,
              isExpanded: true,
              decoration: AppInputDecoration.standard(
                LocaleKeys.admin_teams_form_category.tr(),
              ).copyWith(errorText: _fieldErrors[_categoryField]),
              items: [
                if (!_isEditing || widget.team?.categoryId == null)
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(
                      LocaleKeys.admin_teams_form_no_category_option.tr(),
                    ),
                  ),
                for (final category in widget.categories)
                  DropdownMenuItem<String?>(
                    value: category.id,
                    child: Text(
                      category.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
              validator: _isEditing && widget.team?.categoryId != null
                  ? (value) =>
                        (value ?? widget.team?.categoryId) == null
                        ? LocaleKeys.admin_common_required_field.tr()
                        : null
                  : null,
            ),
          if (_isEditing)
            DropdownButtonFormField<TeamStatus>(
              initialValue: _status,
              decoration: AppInputDecoration.standard(
                LocaleKeys.admin_teams_form_status.tr(),
              ),
              items: [
                for (final status in TeamStatus.values)
                  DropdownMenuItem(
                    value: status,
                    child: Text(status.translationKey.tr()),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
        ],
      ),
    );
  }
}
