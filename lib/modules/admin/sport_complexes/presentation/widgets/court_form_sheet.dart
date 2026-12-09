import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_error_codes.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_limits.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_requests.dart';

/// El formulario de una cancha de un complejo. Al **agregar** se queda abierto y vacío tras cada cancha (un complejo suele
/// recibir varias seguidas) y avisa de la que acaba de agregar; al **editar** se cierra. Una cancha que no pertenece a ningún
/// complejo solo se edita, y entonces el formulario ofrece darle uno de [complexes] (el backend no deja sacarla de él después).
class CourtFormSheet extends StatefulWidget {
  /// El complejo al que se agrega la cancha; null al editar una que no tiene complejo.
  final ComplexModel? complex;

  /// La cancha que se edita; null para agregar una.
  final ComplexCourtModel? court;

  /// Los complejos que se le pueden dar a una cancha que no tiene uno (los de su administrador).
  final List<ComplexModel> complexes;
  final Future<ComplexCourtModel> Function(Map<String, dynamic> request) onSave;

  const CourtFormSheet({
    super.key,
    this.complex,
    this.court,
    this.complexes = const [],
    required this.onSave,
  });

  /// Abre el formulario.
  static Future<void> show(
    BuildContext context, {
    ComplexModel? complex,
    ComplexCourtModel? court,
    List<ComplexModel> complexes = const [],
    required Future<ComplexCourtModel> Function(Map<String, dynamic> request)
    onSave,
  }) {
    return showAdminFormSheet<void>(
      context,
      builder: (_) => CourtFormSheet(
        complex: complex,
        court: court,
        complexes: complexes,
        onSave: onSave,
      ),
    );
  }

  @override
  State<CourtFormSheet> createState() => _CourtFormSheetState();
}

class _CourtFormSheetState extends State<CourtFormSheet> {
  static const String _nameField = 'name';

  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  late final _name = TextEditingController(text: widget.court?.name);
  late final _location = TextEditingController(text: widget.court?.location);
  late final _description = TextEditingController(
    text: widget.court?.description,
  );

  /// El complejo que se le da a una cancha que no tenía; null la deja como está.
  String? _complexIdToAssign;
  bool _isSaving = false;
  String? _errorMessage;

  /// Confirma la cancha que se acaba de agregar: dice a quien mira que el formulario se vació a propósito.
  String? _addedMessage;
  Map<String, String> _fieldErrors = const {};

  bool get _isEditing => widget.court != null;

  /// El backend no puede sacar una cancha de su complejo: solo a una que no tiene se le ofrece uno.
  bool get _canAssignComplex =>
      widget.court != null && widget.court!.sportComplexId == null;

  @override
  void dispose() {
    _nameFocus.dispose();
    _name.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _addedMessage = null;
      _fieldErrors = const {};
    });
    try {
      final saved = await widget.onSave(_buildRequest());
      if (!mounted) return;
      if (_isEditing) {
        Navigator.of(context).pop();
      } else {
        _startNextCourt(saved);
      }
    } catch (error) {
      if (mounted) _explain(AdminFailure.of(error));
    }
  }

  Map<String, dynamic> _buildRequest() {
    final court = widget.court;
    if (court != null) {
      return buildUpdateCourtRequest(
        name: _name.text,
        description: _description.text,
        location: _location.text,
        complexIdToAssign: _canAssignComplex ? _complexIdToAssign : null,
      );
    }
    return buildCreateCourtRequest(
      name: _name.text,
      description: _description.text,
      location: _location.text,
      complexId: widget.complex!.id,
    );
  }

  /// Deja el formulario vacío y listo para la siguiente cancha del complejo.
  void _startNextCourt(ComplexCourtModel added) {
    _formKey.currentState!.reset();
    _name.clear();
    _location.clear();
    _description.clear();
    setState(() {
      _isSaving = false;
      _addedMessage = LocaleKeys.admin_sport_complexes_messages_court_created
          .tr(namedArgs: {'name': added.name});
    });
    _nameFocus.requestFocus();
  }

  /// Un 409 sin campo (un backend anterior) solo puede ser un nombre repetido.
  void _explain(AdminFailure failure) {
    final fieldErrors = <String, String>{};
    for (final entry in failure.fieldCodes.entries) {
      final known = CourtErrorCode.values
          .where((code) => code.apiCode == entry.value)
          .firstOrNull;
      if (known != null) fieldErrors[entry.key] = known.translationKey.tr();
    }
    if (failure.isConflict) {
      fieldErrors[_nameField] = CourtErrorCode.nameAlreadyExists.translationKey
          .tr();
    }
    final knownMessage = failure.firstOf(
      CourtErrorCode.values,
      (code) => code.apiCode,
    );
    setState(() {
      _isSaving = false;
      _fieldErrors = fieldErrors;
      _errorMessage = fieldErrors.isEmpty
          ? (knownMessage?.translationKey.tr() ??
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

  String _title() {
    if (!_isEditing) {
      return LocaleKeys.admin_sport_complexes_courts_create_title.tr(
        namedArgs: {'name': widget.complex?.name ?? ''},
      );
    }
    final complex = widget.complex;
    return complex == null
        ? LocaleKeys.admin_sport_complexes_courts_edit_title_without_complex
              .tr()
        : LocaleKeys.admin_sport_complexes_courts_edit_title.tr(
            namedArgs: {'name': complex.name},
          );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title: _title(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        saveLabel: _isEditing
            ? null
            : LocaleKeys.admin_sport_complexes_courts_add.tr(),
        onSave: _save,
        fields: [
          if (_addedMessage != null)
            Text(
              _addedMessage!,
              style: AppTextStyles.secondary.copyWith(color: palette.actionInk),
            ),
          if (!_isEditing)
            Text(
              LocaleKeys.admin_sport_complexes_courts_form_hint.tr(),
              style: AppTextStyles.caption.copyWith(color: palette.ink3),
            ),
          TextFormField(
            controller: _name,
            focusNode: _nameFocus,
            autofocus: !_isEditing,
            maxLength: ComplexLimits.courtNameMaxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration:
                AppInputDecoration.standard(
                  LocaleKeys.admin_common_name.tr(),
                ).copyWith(
                  hintText: LocaleKeys
                      .admin_sport_complexes_courts_name_placeholder
                      .tr(),
                  errorText: _fieldErrors[_nameField],
                ),
            validator: _requiredName,
          ),
          TextFormField(
            controller: _location,
            maxLength: ComplexLimits.courtLocationMaxLength,
            decoration:
                AppInputDecoration.standard(
                  LocaleKeys.admin_sport_complexes_courts_location.tr(),
                ).copyWith(
                  hintText: LocaleKeys
                      .admin_sport_complexes_courts_location_placeholder
                      .tr(),
                  errorText: _fieldErrors['location'],
                ),
          ),
          TextFormField(
            controller: _description,
            maxLength: ComplexLimits.courtDescriptionMaxLength,
            minLines: 1,
            maxLines: 3,
            decoration: AppInputDecoration.standard(
              LocaleKeys.admin_common_description.tr(),
            ).copyWith(errorText: _fieldErrors['description']),
          ),
          if (_canAssignComplex) _buildComplexPicker(),
        ],
      ),
    );
  }

  Widget _buildComplexPicker() {
    return DropdownButtonFormField<String?>(
      initialValue: _complexIdToAssign,
      isExpanded: true,
      decoration:
          AppInputDecoration.standard(
            LocaleKeys.admin_sport_complexes_courts_complex.tr(),
          ).copyWith(
            helperText: LocaleKeys.admin_sport_complexes_courts_assign_hint
                .tr(),
            helperMaxLines: 3,
            errorText: _fieldErrors['idSportComplex'],
          ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(
            LocaleKeys.admin_sport_complexes_courts_keep_without_complex.tr(),
          ),
        ),
        for (final complex in widget.complexes)
          DropdownMenuItem<String?>(
            value: complex.id,
            child: Text(complex.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (complexId) => setState(() => _complexIdToAssign = complexId),
    );
  }
}
