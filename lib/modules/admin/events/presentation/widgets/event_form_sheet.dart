import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/modules/admin/billing/domain/advanced_format_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_capability.dart';
import 'package:sport_platform/modules/admin/billing/presentation/plan_access_helpers.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_format_option.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_venue.dart';
import 'package:sport_platform/modules/admin/events/domain/event_error_code.dart';
import 'package:sport_platform/modules/admin/events/domain/event_form_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/event_status_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';

class EventFormSheet extends StatefulWidget {
  final EventModel? event;
  final List<EventFormatOption> formats;
  final List<EventVenue>? venues;
  final DateTime today;
  final Future<void> Function(Map<String, dynamic> request) onSave;

  const EventFormSheet({
    super.key,
    this.event,
    required this.formats,
    required this.venues,
    required this.today,
    required this.onSave,
  });

  static Future<bool> show(
    BuildContext context, {
    EventModel? event,
    required List<EventFormatOption> formats,
    required List<EventVenue>? venues,
    required DateTime today,
    required Future<void> Function(Map<String, dynamic> request) onSave,
  }) async {
    final result = await showAdminFormSheet<bool>(
      context,
      builder: (_) => EventFormSheet(
        event: event,
        formats: formats,
        venues: venues,
        today: today,
        onSave: onSave,
      ),
    );
    return result == true;
  }

  @override
  State<EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<EventFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.event?.name);
  late final _description = TextEditingController(
    text: widget.event?.description,
  );
  late final _minPlayers = TextEditingController(
    text: widget.event?.minPlayersPerTeam?.toString(),
  );
  late final _maxPlayers = TextEditingController(
    text: widget.event?.maxPlayersPerTeam?.toString(),
  );
  /// Un evento nuevo arranca con el primer formato que el plan permite: uno apagado no se podría guardar.
  late String? _formatId = widget.event != null
      ? widget.event!.eventFormatId
      : widget.formats.where((format) => !_isFormatOutsidePlan(format)).firstOrNull?.id;
  late DateTime _startDate =
      widget.event?.startDate ??
      DateTime(widget.today.year, widget.today.month, widget.today.day);
  late DateTime _endDate =
      widget.event?.endDate ??
      DateTime(widget.today.year, widget.today.month, widget.today.day);
  late EventStatus _status = widget.event?.statusType ?? EventStatus.upcoming;
  late bool _isPublic = widget.event?.isPublic ?? false;
  late final Set<String> _venueIds = {...?widget.event?.sportComplexIds};
  bool _isSaving = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = const {};

  bool get _isEditing => widget.event != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _minPlayers.dispose();
    _maxPlayers.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() ||
        isEndBeforeStart(_startDate, _endDate)) {
      return;
    }
    final formatId = _formatId;
    if (formatId == null) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });
    final minPlayers = int.tryParse(_minPlayers.text.trim());
    final maxPlayers = int.tryParse(_maxPlayers.text.trim());
    final request = _isEditing
        ? buildUpdateEventRequest(
            name: _name.text,
            eventFormatId: formatId,
            status: _status,
            startDate: _startDate,
            endDate: _endDate,
            minPlayers: minPlayers,
            maxPlayers: maxPlayers,
            isPublic: _isPublic,
            venueIds: widget.venues == null ? null : _venueIds.toList(),
          )
        : buildCreateEventRequest(
            name: _name.text,
            description: _description.text,
            eventFormatId: formatId,
            status: _status,
            startDate: _startDate,
            endDate: _endDate,
            minPlayers: minPlayers,
            maxPlayers: maxPlayers,
            isPublic: _isPublic,
            venueIds: widget.venues == null ? null : _venueIds.toList(),
          );
    try {
      await widget.onSave(request);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _explain(AdminFailure.of(error));
    }
  }

  void _explain(AdminFailure failure) {
    final fieldErrors = <String, String>{};
    for (final field in failure.fieldCodes.keys) {
      fieldErrors[field] = LocaleKeys.admin_events_form_field_rejected.tr();
    }
    final known = failure.firstOf(
      EventErrorCode.values,
      (code) => code.apiCode,
    );
    setState(() {
      _isSaving = false;
      _fieldErrors = fieldErrors;
      _errorMessage = fieldErrors.isEmpty
          ? (known?.translationKey.tr() ??
                describeFailure(
                  failure,
                  fallbackKey: LocaleKeys.admin_common_save_error,
                ))
          : null;
    });
  }

  /// Un formato con reglas avanzadas se apaga si el plan no las incluye, salvo el que el evento ya tiene (ese sigue valiendo).
  bool _isFormatOutsidePlan(EventFormatOption format) =>
      !planIncludes(PlanCapability.advancedFormats) && isAdvancedFormatStructure(format.structure) && format.id != widget.event?.eventFormatId;

  /// Al menos un formato está apagado: la pista bajo el selector explica por qué.
  bool get _hasFormatsOutsidePlan => widget.formats.any(_isFormatOutsidePlan);

  String _formatLabel(EventFormatOption format) =>
      _isFormatOutsidePlan(format) ? '${format.name} · ${LocaleKeys.admin_events_form_format_not_in_plan.tr()}' : format.name;

  String? _required(String? value) => (value == null || value.trim().isEmpty)
      ? LocaleKeys.admin_common_required_field.tr()
      : null;

  String? _validateDates() {
    if (isEndBeforeStart(_startDate, _endDate)) {
      return LocaleKeys.admin_events_form_validation_end_before_start.tr();
    }
    return null;
  }

  String? _validateMaximum() {
    final min = int.tryParse(_minPlayers.text.trim());
    final max = int.tryParse(_maxPlayers.text.trim());
    return isMaxBelowMin(min, max)
        ? LocaleKeys.admin_events_form_validation_max_below_min.tr()
        : null;
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (start) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
      if (!_isEditing) {
        _status =
            deriveEventStatus(_startDate, _endDate, widget.today) ??
            EventStatus.upcoming;
      }
    });
  }

  String _dateLabel(DateTime date) =>
      MaterialLocalizations.of(context).formatMediumDate(date);

  @override
  Widget build(BuildContext context) {
    context.locale;
    final suggestion = suggestEventStatus(
      chosen: _status,
      fromDates: deriveEventStatus(_startDate, _endDate, widget.today),
    );
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title:
            (_isEditing
                    ? LocaleKeys.admin_events_form_edit_title
                    : LocaleKeys.admin_events_form_create_title)
                .tr(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onSave: _save,
        fields: [
          TextFormField(
            controller: _name,
            maxLength: EventLimits.nameMaxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: AppInputDecoration.standard(
              LocaleKeys.admin_events_form_name.tr(),
            ).copyWith(errorText: _fieldErrors[EventFormField.name]),
            validator: _required,
          ),
          TextFormField(
            controller: _description,
            maxLength: EventLimits.descriptionMaxLength,
            maxLines: 3,
            enabled: !_isEditing,
            decoration: AppInputDecoration.standard(
              LocaleKeys.admin_events_form_description.tr(),
            ).copyWith(errorText: _fieldErrors[EventFormField.description]),
          ),
          DropdownButtonFormField<String>(
            initialValue:
                _formatId != null &&
                    widget.formats.any((option) => option.id == _formatId)
                ? _formatId
                : null,
            isExpanded: true,
            decoration: AppInputDecoration.standard(
              LocaleKeys.admin_events_form_event_type.tr(),
            ).copyWith(errorText: _fieldErrors[EventFormField.eventFormat]),
            items: [
              for (final format in widget.formats)
                DropdownMenuItem(
                  value: format.id,
                  enabled: !_isFormatOutsidePlan(format),
                  child: Text(_formatLabel(format), overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: widget.formats.isEmpty
                ? null
                : (value) => setState(() => _formatId = value),
            validator: (value) => value == null && widget.event == null
                ? LocaleKeys.admin_common_required_field.tr()
                : null,
          ),
          if (widget.formats.isEmpty)
            Text(LocaleKeys.admin_events_form_no_formats_hint.tr()),
          if (_hasFormatsOutsidePlan) Text(LocaleKeys.admin_events_form_formats_plan_hint.tr()),
          _dateField(
            label: LocaleKeys.admin_events_form_start_date.tr(),
            value: _dateLabel(_startDate),
            error: _fieldErrors[EventFormField.startDate],
            onTap: () => _pickDate(start: true),
          ),
          _dateField(
            label: LocaleKeys.admin_events_form_end_date.tr(),
            value: _dateLabel(_endDate),
            error: _validateDates() ?? _fieldErrors[EventFormField.endDate],
            onTap: () => _pickDate(start: false),
          ),
          DropdownButtonFormField<EventStatus>(
            initialValue: _status,
            isExpanded: true,
            decoration: AppInputDecoration.standard(
              LocaleKeys.admin_events_form_status.tr(),
            ).copyWith(errorText: _fieldErrors[EventFormField.status]),
            items: [
              for (final status in selectableEventStatuses)
                DropdownMenuItem(
                  value: status,
                  child: Text(eventStatusLabelKey(status).tr()),
                ),
            ],
            onChanged: (status) {
              if (status != null) setState(() => _status = status);
            },
          ),
          Text(LocaleKeys.admin_events_form_status_auto_hint.tr()),
          if (suggestion != null)
            ActionChip(
              label: Text(
                LocaleKeys.admin_events_form_status_suggestion_apply.tr(),
              ),
              onPressed: () => setState(() => _status = suggestion),
            ),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _minPlayers,
                  keyboardType: TextInputType.number,
                  decoration:
                      AppInputDecoration.standard(
                        LocaleKeys.admin_events_form_min_players.tr(),
                      ).copyWith(
                        errorText: _fieldErrors[EventFormField.minPlayers],
                      ),
                  validator: (value) =>
                      _validatePlayerCount(value, EventFormField.minPlayers),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextFormField(
                  controller: _maxPlayers,
                  keyboardType: TextInputType.number,
                  decoration:
                      AppInputDecoration.standard(
                        LocaleKeys.admin_events_form_max_players.tr(),
                      ).copyWith(
                        errorText: _fieldErrors[EventFormField.maxPlayers],
                      ),
                  validator: (value) =>
                      _validatePlayerCount(value, EventFormField.maxPlayers) ??
                      _validateMaximum(),
                ),
              ),
            ],
          ),
          Text(LocaleKeys.admin_events_form_players_hint.tr()),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(LocaleKeys.admin_events_form_is_public.tr()),
            subtitle: Text(LocaleKeys.admin_events_form_is_public_hint.tr()),
            value: _isPublic,
            onChanged: (value) => setState(() => _isPublic = value),
          ),
          if (widget.venues != null) ...[
            Text(LocaleKeys.admin_events_form_venues_title.tr()),
            Text(LocaleKeys.admin_events_form_venues_hint.tr()),
            if (widget.venues!.isEmpty)
              Text(LocaleKeys.admin_events_form_venues_none.tr())
            else
              for (final venue in widget.venues!)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _venueIds.contains(venue.id),
                  title: Text(venue.name),
                  subtitle: Text(
                    venue.courtCount == 0
                        ? LocaleKeys.admin_events_form_venue_no_courts.tr()
                        : LocaleKeys.admin_events_form_venue_courts.tr(
                            namedArgs: {'count': '${venue.courtCount}'},
                          ),
                  ),
                  onChanged: (checked) => setState(() {
                    if (checked == true) {
                      _venueIds.add(venue.id);
                    } else {
                      _venueIds.remove(venue.id);
                    }
                  }),
                ),
          ],
        ],
      ),
    );
  }

  String? _validatePlayerCount(String? value, String field) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return _fieldErrors[field];
    final count = int.tryParse(trimmed);
    if (count == null) {
      return LocaleKeys.admin_events_form_validation_integer.tr();
    }
    if (count < EventLimits.minPlayersPerTeam) {
      return LocaleKeys.admin_events_form_validation_min_value.tr(
        namedArgs: {'min': '${EventLimits.minPlayersPerTeam}'},
      );
    }
    return _fieldErrors[field];
  }

  Widget _dateField({
    required String label,
    required String value,
    required String? error,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: _isSaving ? null : onTap,
    child: InputDecorator(
      decoration: AppInputDecoration.standard(label).copyWith(errorText: error),
      child: Row(
        children: [
          Expanded(child: Text(value)),
          const Icon(Icons.calendar_today_outlined),
        ],
      ),
    ),
  );
}
