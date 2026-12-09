import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/modules/admin/event_formats/data/models/event_format_model.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/event_format_error_code.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/event_format_request.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_rule.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_rules.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_structure.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/tiebreaker_criterion.dart';
import 'package:sport_platform/modules/admin/event_formats/presentation/widgets/rule_fields.dart';
import 'package:sport_platform/modules/admin/event_formats/presentation/widgets/tiebreaker_order_field.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';

/// El formulario de un formato (alta y edición). Muestra solo las reglas de la estructura elegida (`ruleNamesByStructure`) y
/// solo valida y envía esas. Recibe lo que hace al guardar ([onSave], que lanza el error de la petición) y se cierra solo
/// cuando sale bien; si el backend rechaza algo lo explica bajo su campo o encima de los botones.
class EventFormatFormSheet extends StatefulWidget {
  /// El formato que se edita; null para crear uno.
  final EventFormatModel? format;
  final Future<void> Function(Map<String, dynamic> request) onSave;

  const EventFormatFormSheet({super.key, this.format, required this.onSave});

  /// Abre el formulario. Devuelve true si se guardó.
  static Future<bool> show(BuildContext context, {EventFormatModel? format, required Future<void> Function(Map<String, dynamic> request) onSave}) async {
    final saved = await showAdminFormSheet<bool>(context, builder: (_) => EventFormatFormSheet(format: format, onSave: onSave));
    return saved == true;
  }

  @override
  State<EventFormatFormSheet> createState() => _EventFormatFormSheetState();
}

class _EventFormatFormSheetState extends State<EventFormatFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.format?.name);
  late final _description = TextEditingController(text: widget.format?.description);

  /// Null solo al editar un formato anterior a las reglas: la persona tiene que elegir una.
  late FormatStructure? _structure = widget.format == null ? FormatStructure.initial : widget.format!.structure;
  late final CompleteFormatRules _initialRules = CompleteFormatRules.fillMissing(widget.format?.rules ?? FormatRules.none);

  /// Una regla que la estructura no usa solo se oculta: conserva su valor por si la persona cambia de idea.
  late final Map<FormatRule, TextEditingController> _numbers = {
    for (final entry in _initialRules.numbers.entries) entry.key: TextEditingController(text: '${entry.value}'),
  };
  late final Map<FormatRule, bool> _flags = {..._initialRules.flags};
  late List<TiebreakerCriterion> _tiebreakers = [..._initialRules.tiebreakers];

  bool _isSaving = false;
  String? _errorMessage;

  /// Campo (`name`, `pointsForWin`…) → lo que el backend rechazó de él, ya traducido.
  Map<String, String> _fieldErrors = const {};

  bool get _isEditing => widget.format != null;
  bool get _isWithoutRules => _isEditing && widget.format!.structure == null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    for (final controller in _numbers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _uses(FormatRule rule) => isRuleApplicable(_structure, rule);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });
    final request = buildEventFormatRequest(
      name: _name.text,
      description: _description.text,
      structure: _structure!,
      rules: _readRules(),
      isCreate: !_isEditing,
    );
    try {
      await widget.onSave(request);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _explain(AdminFailure.of(error));
    }
  }

  CompleteFormatRules _readRules() => CompleteFormatRules.fromValues(
        numbers: {for (final entry in _numbers.entries) entry.key: int.tryParse(entry.value.text.trim()) ?? 0},
        flags: _flags,
        tiebreakers: _tiebreakers,
      );

  /// Un código que cada campo conoce va bajo ese campo; lo demás, sobre los botones.
  void _explain(AdminFailure failure) {
    final fieldErrors = <String, String>{};
    for (final entry in failure.fieldCodes.entries) {
      final known = EventFormatErrorCode.fromApi(entry.value);
      if (known != null) fieldErrors[entry.key] = known.translationKey.tr();
    }
    final knownMessage = failure.firstOf(EventFormatErrorCode.values, (code) => code.apiCode);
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

  /// Un número entero dentro de los márgenes de su regla.
  FormFieldValidator<String> _numberValidator(FormatRule rule) => (value) {
        final number = int.tryParse((value ?? '').trim());
        if (number == null) return LocaleKeys.admin_common_required_field.tr();
        final limits = rule.limits!;
        if (!limits.contains(number)) {
          return LocaleKeys.admin_event_formats_errors_number_range.tr(namedArgs: {'min': '${limits.min}', 'max': '${limits.max}'});
        }
        return null;
      };

  /// Victoria ≥ empate ≥ derrota y victoria > derrota, juzgados con los tres campos; pasa mientras alguno esté vacío.
  String? _pointsOrderValidator(String? value) {
    final base = _numberValidator(FormatRule.pointsForWin)(value);
    if (base != null) return base;
    final win = int.tryParse(_numbers[FormatRule.pointsForWin]!.text.trim());
    final draw = int.tryParse(_numbers[FormatRule.pointsForDraw]!.text.trim());
    final loss = int.tryParse(_numbers[FormatRule.pointsForLoss]!.text.trim());
    if (win == null || draw == null || loss == null) return null;
    return isPointsOrderValid(win, draw, loss) ? null : LocaleKeys.admin_event_formats_errors_points_order.tr();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title: _isEditing ? LocaleKeys.admin_event_formats_form_edit_title.tr() : LocaleKeys.admin_event_formats_form_create_title.tr(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onSave: _save,
        fields: [
          if (_isWithoutRules) RuleHint(LocaleKeys.admin_event_formats_form_without_rules_notice.tr()),
          TextFormField(
            controller: _name,
            maxLength: EventFormatLimits.nameMaxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_event_formats_form_fields_name.tr()).copyWith(errorText: _fieldErrors['name']),
            validator: _requiredText,
          ),
          TextFormField(
            controller: _description,
            maxLength: EventFormatLimits.descriptionMaxLength,
            minLines: 1,
            maxLines: 3,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_event_formats_form_fields_description.tr()).copyWith(errorText: _fieldErrors['description']),
          ),
          ..._buildStructureField(),
          ..._buildGroupFields(),
          ..._buildSwissFields(),
          ..._buildPointsTableFields(),
          ..._buildKnockoutFields(),
        ],
      ),
    );
  }

  /// El selector de estructura y, debajo, qué significa la elegida.
  List<Widget> _buildStructureField() => [
        DropdownButtonFormField<FormatStructure>(
          initialValue: _structure,
          isExpanded: true,
          decoration: AppInputDecoration.standard(LocaleKeys.admin_event_formats_form_fields_structure.tr()).copyWith(errorText: _fieldErrors['structure'], errorMaxLines: 3),
          items: [for (final structure in FormatStructure.values) DropdownMenuItem(value: structure, child: Text(structure.nameKey.tr(), overflow: TextOverflow.ellipsis))],
          validator: (value) => value == null ? LocaleKeys.admin_common_required_field.tr() : null,
          onChanged: (structure) => setState(() => _structure = structure),
        ),
        if (_structure != null) RuleHint(_structure!.hintKey.tr()),
      ];

  List<Widget> _buildGroupFields() => [
        if (_uses(FormatRule.groupCount)) ...[
          RuleSectionTitle(LocaleKeys.admin_event_formats_form_sections_groups.tr()),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _numberField(FormatRule.groupCount)),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _numberField(FormatRule.teamsAdvancingPerGroup)),
            ],
          ),
        ],
      ];

  List<Widget> _buildSwissFields() => [
        if (_uses(FormatRule.swissRounds)) ...[
          RuleSectionTitle(LocaleKeys.admin_event_formats_form_sections_swiss.tr()),
          _numberField(FormatRule.swissRounds),
          RuleHint(LocaleKeys.admin_event_formats_form_swiss_rounds_hint.tr()),
        ],
      ];

  List<Widget> _buildPointsTableFields() => [
        if (_uses(FormatRule.pointsForWin)) ...[
          RuleSectionTitle(
            (_uses(FormatRule.groupCount)
                    ? LocaleKeys.admin_event_formats_form_sections_points_table_in_groups
                    : LocaleKeys.admin_event_formats_form_sections_points_table)
                .tr(),
          ),
          if (_uses(FormatRule.roundTrip)) _switchField(FormatRule.roundTrip, hintKey: LocaleKeys.admin_event_formats_form_round_trip_hint),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _numberField(FormatRule.pointsForWin, validator: _pointsOrderValidator)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _numberField(FormatRule.pointsForDraw)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _numberField(FormatRule.pointsForLoss)),
            ],
          ),
          TiebreakerOrderField(
            order: _tiebreakers,
            serverError: _fieldErrors[FormatRule.tiebreakers.apiField],
            onChanged: (order) => setState(() => _tiebreakers = order),
          ),
        ],
      ];

  List<Widget> _buildKnockoutFields() => [
        if (_uses(FormatRule.knockoutRoundTrip)) ...[
          RuleSectionTitle(LocaleKeys.admin_event_formats_form_sections_knockout.tr()),
          if (_uses(FormatRule.playoffTeams)) ...[
            _numberField(FormatRule.playoffTeams),
            RuleHint(LocaleKeys.admin_event_formats_form_playoff_teams_hint.tr()),
          ],
          _switchField(FormatRule.knockoutRoundTrip, hintKey: LocaleKeys.admin_event_formats_form_knockout_round_trip_hint),
          if (_uses(FormatRule.thirdPlaceMatch)) _switchField(FormatRule.thirdPlaceMatch),
          if (_uses(FormatRule.grandFinalReset)) _switchField(FormatRule.grandFinalReset, hintKey: LocaleKeys.admin_event_formats_form_grand_final_reset_hint),
        ],
      ];

  Widget _numberField(FormatRule rule, {FormFieldValidator<String>? validator}) => RuleNumberField(
        rule: rule,
        controller: _numbers[rule]!,
        validator: validator ?? _numberValidator(rule),
        serverError: _fieldErrors[rule.apiField],
      );

  Widget _switchField(FormatRule rule, {String? hintKey}) => RuleSwitch(
        rule: rule,
        value: _flags[rule]!,
        hint: hintKey?.tr(),
        serverError: _fieldErrors[rule.apiField],
        onChanged: (value) => setState(() => _flags[rule] = value),
      );
}
