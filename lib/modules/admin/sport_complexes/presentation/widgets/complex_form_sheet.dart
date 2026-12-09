import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_error_codes.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_limits.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_requests.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/geo_point.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/widgets/map_location_picker.dart';

/// El formulario de un complejo (alta y edición): nombre, descripción, su ubicación en el mapa (obligatoria) y su dirección,
/// que se completa sola al marcar el punto. Recibe lo que hace al guardar ([onSave], que lanza el error de la petición) y
/// se cierra solo cuando sale bien; si el backend rechaza algo lo explica bajo su campo o encima de los botones.
class ComplexFormSheet extends StatefulWidget {
  /// El complejo que se edita; null para crear uno.
  final ComplexModel? complex;
  final Future<void> Function(Map<String, dynamic> request) onSave;

  const ComplexFormSheet({super.key, this.complex, required this.onSave});

  /// Abre el formulario. Devuelve true si se guardó.
  static Future<bool> show(BuildContext context, {ComplexModel? complex, required Future<void> Function(Map<String, dynamic> request) onSave}) async {
    final saved = await showAdminFormSheet<bool>(context, builder: (_) => ComplexFormSheet(complex: complex, onSave: onSave));
    return saved == true;
  }

  @override
  State<ComplexFormSheet> createState() => _ComplexFormSheetState();
}

class _ComplexFormSheetState extends State<ComplexFormSheet> {
  static const String _nameField = 'name';
  static const String _descriptionField = 'description';
  static const String _addressField = 'location';
  static const String _pointField = 'mapPoint';

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.complex?.name);
  late final _description = TextEditingController(text: widget.complex?.description);
  late final _address = TextEditingController(text: widget.complex?.location);
  late GeoPoint? _point = widget.complex?.point;

  /// La última dirección que el mapa escribió en el campo, para distinguirla de una que la persona escribió o corrigió.
  String _lastSuggestedAddress = '';
  bool _isSaving = false;
  bool _showPointRequired = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _address.dispose();
    super.dispose();
  }

  void _onPointSelected(GeoPoint point) => setState(() {
        _point = point;
        _showPointRequired = false;
        _fieldErrors = {for (final entry in _fieldErrors.entries) if (entry.key != _pointField) entry.key: entry.value};
      });

  /// El mapa propone la dirección del punto, pero solo rellena el campo mientras esté vacío o conserve una propuesta anterior:
  /// una dirección escrita o corregida a mano nunca se pisa.
  void _onAddressSuggested(String address) {
    final isLeftToTheMap = _address.text.trim().isEmpty || _address.text == _lastSuggestedAddress;
    if (!isLeftToTheMap) return;
    _lastSuggestedAddress = address.length > ComplexLimits.complexAddressMaxLength ? address.substring(0, ComplexLimits.complexAddressMaxLength) : address;
    _address.text = _lastSuggestedAddress;
  }

  Future<void> _save() async {
    final point = _point;
    final isValid = _formKey.currentState!.validate();
    if (point == null) setState(() => _showPointRequired = true);
    if (!isValid || point == null) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });
    final build = widget.complex == null ? buildCreateComplexRequest : buildUpdateComplexRequest;
    final request = build(name: _name.text, description: _description.text, address: _address.text, point: point);
    try {
      await widget.onSave(request);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _explain(AdminFailure.of(error));
    }
  }

  /// El backend reporta la ubicación como `latitude` o `longitude`; el formulario tiene un solo campo para las dos.
  void _explain(AdminFailure failure) {
    final fieldErrors = <String, String>{};
    for (final entry in failure.fieldCodes.entries) {
      final known = ComplexErrorCode.values.where((code) => code.apiCode == entry.value).firstOrNull;
      if (known == null) continue;
      final isCoordinate = entry.key == 'latitude' || entry.key == 'longitude';
      fieldErrors[isCoordinate ? _pointField : entry.key] = known.translationKey.tr();
    }
    final knownMessage = failure.firstOf(ComplexErrorCode.values, (code) => code.apiCode);
    setState(() {
      _isSaving = false;
      _fieldErrors = fieldErrors;
      _errorMessage = fieldErrors.isEmpty
          ? (knownMessage?.translationKey.tr() ?? describeFailure(failure, fallbackKey: LocaleKeys.admin_common_save_error))
          : null;
    });
  }

  String? _requiredName(String? value) => (value == null || value.trim().isEmpty) ? LocaleKeys.admin_common_required_field.tr() : null;

  @override
  Widget build(BuildContext context) {
    context.locale;
    final isEditing = widget.complex != null;
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title: isEditing ? LocaleKeys.admin_sport_complexes_form_edit_title.tr() : LocaleKeys.admin_sport_complexes_form_create_title.tr(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onSave: _save,
        fields: [
          TextFormField(
            controller: _name,
            maxLength: ComplexLimits.complexNameMaxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_common_name.tr()).copyWith(errorText: _fieldErrors[_nameField]),
            validator: _requiredName,
          ),
          TextFormField(
            controller: _description,
            maxLength: ComplexLimits.complexDescriptionMaxLength,
            minLines: 1,
            maxLines: 3,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_common_description.tr()).copyWith(errorText: _fieldErrors[_descriptionField]),
          ),
          _buildMapField(),
          TextFormField(
            controller: _address,
            maxLength: ComplexLimits.complexAddressMaxLength,
            minLines: 1,
            maxLines: 3,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_sport_complexes_form_address.tr()).copyWith(
              hintText: LocaleKeys.admin_sport_complexes_form_address_placeholder.tr(),
              helperText: LocaleKeys.admin_sport_complexes_form_address_hint.tr(),
              helperMaxLines: 3,
              errorText: _fieldErrors[_addressField],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapField() {
    final palette = context.palette;
    final pointError = _fieldErrors[_pointField] ?? (_showPointRequired ? LocaleKeys.admin_sport_complexes_form_point_required.tr() : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(LocaleKeys.admin_sport_complexes_form_map_point.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
        const SizedBox(height: AppSpacing.sm),
        MapLocationPicker(point: _point, onPointSelected: _onPointSelected, onAddressSuggested: _onAddressSuggested),
        if (pointError != null) Text(pointError, style: AppTextStyles.caption.copyWith(color: palette.liveInk)),
      ],
    );
  }
}
