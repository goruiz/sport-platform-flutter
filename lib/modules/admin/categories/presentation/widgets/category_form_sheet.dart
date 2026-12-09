import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/modules/admin/categories/data/models/category_model.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_error_code.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_gender_rule.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';

/// El formulario de una categoría (alta y edición). Recibe lo que hace al guardar ([onSave], que lanza el error de la
/// petición) y se cierra solo cuando sale bien; si el backend rechaza algo lo explica bajo su campo o encima de los botones.
class CategoryFormSheet extends StatefulWidget {
  /// La categoría que se edita; null para crear una.
  final CategoryModel? category;
  final Future<void> Function(Map<String, dynamic> request) onSave;

  const CategoryFormSheet({super.key, this.category, required this.onSave});

  /// Abre el formulario. Devuelve true si se guardó.
  static Future<bool> show(BuildContext context, {CategoryModel? category, required Future<void> Function(Map<String, dynamic> request) onSave}) async {
    final saved = await showAdminFormSheet<bool>(context, builder: (_) => CategoryFormSheet(category: category, onSave: onSave));
    return saved == true;
  }

  @override
  State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);
  late final _description = TextEditingController(text: widget.category?.description);
  late final _minAge = TextEditingController(text: _ageText(widget.category?.minAge));
  late final _maxAge = TextEditingController(text: _ageText(widget.category?.maxAge));
  late CategoryGenderRule _gender = widget.category?.gender ?? CategoryGenderRule.any;

  bool _isSaving = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = const {};

  /// Una edad de 0 es «sin límite»: el campo queda vacío en vez de mostrar un 0 que parece una edad.
  static String _ageText(int? age) => hasAgeLimit(age) ? '$age' : '';

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _minAge.dispose();
    _maxAge.dispose();
    super.dispose();
  }

  int? _parseAge(TextEditingController controller) => int.tryParse(controller.text.trim());

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _fieldErrors = const {};
    });
    final request = buildCategoryRequest(
      name: _name.text,
      description: _description.text,
      gender: _gender,
      minAge: _parseAge(_minAge),
      maxAge: _parseAge(_maxAge),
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
      final known = CategoryErrorCode.values.where((code) => code.apiCode == entry.value).firstOrNull;
      if (known != null) fieldErrors[entry.key] = known.translationKey.tr();
    }
    final knownMessage = failure.firstOf(CategoryErrorCode.values, (code) => code.apiCode);
    setState(() {
      _isSaving = false;
      _fieldErrors = fieldErrors;
      _errorMessage = fieldErrors.isEmpty
          ? (knownMessage?.translationKey.tr() ?? describeFailure(failure, fallbackKey: LocaleKeys.admin_common_save_error))
          : null;
    });
  }

  String? _requiredName(String? value) =>
      (value == null || value.trim().isEmpty) ? LocaleKeys.admin_common_required_field.tr() : null;

  String? _ageValidator(String? value) {
    final age = int.tryParse((value ?? '').trim());
    if (value != null && value.trim().isNotEmpty && (age == null || age < 0 || age > CategoryLimits.maxAgeYears)) {
      return LocaleKeys.admin_categories_errors_age_out_of_range.tr();
    }
    if (isAgeRangeInverted(_parseAge(_minAge), _parseAge(_maxAge))) return LocaleKeys.admin_categories_errors_max_below_min.tr();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final isEditing = widget.category != null;
    return Form(
      key: _formKey,
      child: AdminFormSheetFrame(
        title: isEditing ? LocaleKeys.admin_categories_form_edit_title.tr() : LocaleKeys.admin_categories_form_create_title.tr(),
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onSave: _save,
        fields: [
          TextFormField(
            controller: _name,
            maxLength: CategoryLimits.nameMaxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_common_name.tr()).copyWith(errorText: _fieldErrors['name']),
            validator: _requiredName,
          ),
          TextFormField(
            controller: _description,
            maxLength: CategoryLimits.descriptionMaxLength,
            minLines: 1,
            maxLines: 3,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_common_description.tr()).copyWith(errorText: _fieldErrors['description']),
          ),
          DropdownButtonFormField<CategoryGenderRule>(
            initialValue: _gender,
            decoration: AppInputDecoration.standard(LocaleKeys.admin_categories_form_gender.tr()).copyWith(errorText: _fieldErrors['gender']),
            items: [for (final rule in CategoryGenderRule.values) DropdownMenuItem(value: rule, child: Text(rule.translationKey.tr()))],
            onChanged: (rule) => setState(() => _gender = rule ?? CategoryGenderRule.any),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _ageField(_minAge, LocaleKeys.admin_categories_form_min_age.tr(), 'minAge')),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _ageField(_maxAge, LocaleKeys.admin_categories_form_max_age.tr(), 'maxAge')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ageField(TextEditingController controller, String label, String fieldName) => TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: AppInputDecoration.standard(label).copyWith(helperText: LocaleKeys.admin_categories_form_age_hint.tr(), errorText: _fieldErrors[fieldName]),
        validator: _ageValidator,
      );
}
