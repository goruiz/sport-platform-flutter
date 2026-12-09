import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/modules/admin/holidays/data/models/holiday_model.dart';
import 'package:sport_platform/modules/admin/holidays/domain/holiday_error_code.dart';
import 'package:sport_platform/modules/admin/holidays/domain/holiday_request.dart';
import 'package:sport_platform/modules/admin/holidays/presentation/widgets/holiday_day_field.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';

/// El formulario de un descanso o feriado (alta y edición): nombre, primer día, último día (opcional) y si se repite cada año.
/// Recibe lo que hace al guardar ([onSave], que lanza el error de la petición) y se cierra solo cuando sale bien; si el
/// backend rechaza algo lo explica bajo su campo o encima de los botones.
class HolidayFormSheet extends StatefulWidget {
  /// El descanso que se edita; null para crear uno.
  final HolidayModel? holiday;
  final Future<void> Function(Map<String, dynamic> request) onSave;

  const HolidayFormSheet({super.key, this.holiday, required this.onSave});

  /// Abre el formulario. Devuelve true si se guardó.
  static Future<bool> show(
    BuildContext context, {
    HolidayModel? holiday,
    required Future<void> Function(Map<String, dynamic> request) onSave,
  }) async {
    final saved = await showAdminFormSheet<bool>(
      context,
      builder: (_) => HolidayFormSheet(holiday: holiday, onSave: onSave),
    );
    return saved == true;
  }

  @override
  State<HolidayFormSheet> createState() => _HolidayFormSheetState();
}

class _HolidayFormSheetState extends State<HolidayFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.holiday?.name);
  late DateTime? _date = widget.holiday?.date;

  /// El backend responde un solo día con un fin igual al inicio; el formulario lo muestra como «sin fin».
  late DateTime? _endDate = _initialEndDate();
  late bool _recurring = widget.holiday?.recurring ?? false;

  bool _isSaving = false;
  bool _showedDateErrors = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = const {};

  DateTime? _initialEndDate() {
    final holiday = widget.holiday;
    if (holiday == null || holiday.lastDay == holiday.date) return null;
    return holiday.lastDay;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _showedDateErrors = true);
    if (!_formKey.currentState!.validate() ||
        _date == null ||
        isEndBeforeStart(_date, _endDate)) {
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });
    final request = buildHolidayRequest(
      name: _name.text,
      date: _date!,
      endDate: _endDate,
      recurring: _recurring,
    );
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
      final known = HolidayErrorCode.fromApi(entry.value);
      if (known != null) fieldErrors[entry.key] = known.translationKey.tr();
    }
    final knownMessage = failure.firstOf(
      HolidayErrorCode.values,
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

  /// Lo que está mal con el primer día: falta (una vez que se intentó guardar) o lo que dijo el backend.
  String? get _dateError {
    if (_date == null && _showedDateErrors) {
      return LocaleKeys.admin_common_required_field.tr();
    }
    return _fieldErrors['date'];
  }

  String? get _endDateError {
    if (isEndBeforeStart(_date, _endDate)) {
      return HolidayErrorCode.endDateBeforeDate.translationKey.tr();
    }
    return _fieldErrors['endDate'];
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final isEditing = widget.holiday != null;
    final openingDay = _date ?? DateTime.now();
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title: isEditing
            ? LocaleKeys.admin_holidays_form_edit_title.tr()
            : LocaleKeys.admin_holidays_form_create_title.tr(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onSave: _save,
        fields: [
          TextFormField(
            controller: _name,
            maxLength: HolidayLimits.nameMaxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration:
                AppInputDecoration.standard(
                  LocaleKeys.admin_holidays_form_fields_name.tr(),
                ).copyWith(
                  hintText: LocaleKeys.admin_holidays_form_name_placeholder
                      .tr(),
                  errorText: _fieldErrors['name'],
                ),
            validator: _requiredName,
          ),
          HolidayDayField(
            label: LocaleKeys.admin_holidays_form_fields_date.tr(),
            value: _date,
            openingDay: openingDay,
            errorText: _dateError,
            onChanged: (day) => setState(() {
              _date = day;
              _fieldErrors = const {};
            }),
          ),
          HolidayDayField(
            label: LocaleKeys.admin_holidays_form_fields_end_date.tr(),
            value: _endDate,
            openingDay: openingDay,
            helperText: LocaleKeys.admin_holidays_form_end_date_hint.tr(),
            errorText: _endDateError,
            clearTooltip: LocaleKeys.admin_holidays_form_clear_end_date.tr(),
            onChanged: (day) => setState(() {
              _endDate = day;
              _fieldErrors = const {};
            }),
            onClear: () => setState(() {
              _endDate = null;
              _fieldErrors = const {};
            }),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(LocaleKeys.admin_holidays_form_fields_recurring.tr()),
            subtitle: Text(LocaleKeys.admin_holidays_form_recurring_hint.tr()),
            value: _recurring,
            onChanged: (value) => setState(() => _recurring = value),
          ),
        ],
      ),
    );
  }
}
