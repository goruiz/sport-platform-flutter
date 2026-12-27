import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/core/constants/app_constants.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/utils/date_formatters.dart';
import 'package:de_rebote/core/utils/birth_date_rules.dart';

/// La fecha de nacimiento en un formulario: un campo que abre el selector de fechas. Es obligatoria porque la categoría de
/// un equipo puede pedir una edad.
///
/// El selector no ofrece lo que el backend rechazaría (el futuro, ni a alguien de más años de los que puede tener una
/// persona: ver `birth_date_rules.dart`) y abre en una fecha razonable en vez de en hoy.
///
/// La pantalla es dueña del valor ([value]); este campo solo lo dibuja y avisa ([onChanged]). Un valor que llega de fuera
/// (el de la cuenta, leído después de abrir el formulario) se ve porque la clave del campo cambia con él.
class BirthDateField extends StatelessWidget {
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  /// Lo que el backend dijo de este campo (INVALID_BIRTH_DATE), ya traducido; se muestra hasta que se elija otra fecha.
  final String? serverError;

  /// El día de hoy. Solo se pasa en las pruebas.
  final DateTime? today;

  const BirthDateField({super.key, required this.value, required this.onChanged, this.serverError, this.today});

  DateTime get _today => dateOnly(today ?? DateTime.now());

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: ValueKey('birth-date-${value?.toIso8601String()}-$serverError'),
      initialValue: value,
      // Una fecha elegida que no sirve se dice al momento, sin esperar a enviar el formulario.
      autovalidateMode: value == null ? AutovalidateMode.disabled : AutovalidateMode.always,
      validator: _validate,
      builder: (state) {
        final error = state.errorText ?? serverError;
        return InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => _pick(context),
          child: InputDecorator(
            isEmpty: value == null,
            decoration: InputDecoration(
              hintText: LocaleKeys.profile_birth_date.tr(),
              prefixIcon: const Icon(Icons.cake_outlined, size: 20),
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
              errorText: error,
              errorMaxLines: 3,
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
            ),
            child: Text(
              value == null ? '' : DateFormatters.date(value!),
              style: AppTextStyles.bodyLarge,
            ),
          ),
        );
      },
    );
  }

  String? _validate(DateTime? selected) {
    final issue = checkBirthDate(selected, today: _today);
    if (issue == null) return null;
    // Solo el motivo de la edad mínima tiene un número; los demás textos ignoran el argumento.
    return issue.translationKey?.tr(args: [AppConstants.minAccountAgeYears.asText]) ?? LocaleKeys.profile_required.tr();
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? initialBirthDateForPicker(_today),
      firstDate: oldestBirthDate(_today),
      lastDate: _today,
      helpText: LocaleKeys.profile_birth_date.tr(),
    );
    if (picked != null) onChanged(dateOnly(picked));
  }
}
