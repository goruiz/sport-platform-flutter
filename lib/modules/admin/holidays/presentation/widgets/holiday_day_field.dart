import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';

/// Un campo que abre el selector de fechas y muestra el día elegido. Con [onClear] ofrece quitar el día (el fin del descanso es
/// opcional). La pantalla es dueña del valor ([value]); el campo solo lo dibuja y avisa ([onChanged]).
class HolidayDayField extends StatelessWidget {
  /// El selector no ofrece fechas fuera de este margen de años.
  static const int _firstYear = 2000;
  static const int _lastYear = 2100;

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback? onClear;
  final String? clearTooltip;
  final String? helperText;
  final String? errorText;

  /// Con qué día abre el selector cuando aún no hay uno.
  final DateTime openingDay;

  const HolidayDayField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.openingDay,
    this.onClear,
    this.clearTooltip,
    this.helperText,
    this.errorText,
  });

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? openingDay,
      firstDate: DateTime(_firstYear),
      lastDate: DateTime(_lastYear),
      helpText: label,
    );
    if (picked != null) onChanged(DateTime(picked.year, picked.month, picked.day));
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final selected = value;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => _pick(context),
      child: InputDecorator(
        isEmpty: selected == null,
        decoration: InputDecoration(
          labelText: label,
          helperText: helperText,
          helperMaxLines: 2,
          errorText: errorText,
          errorMaxLines: 3,
          suffixIcon: selected != null && onClear != null
              ? IconButton(tooltip: clearTooltip, icon: const Icon(Icons.close), onPressed: onClear)
              : const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        child: Text(selected == null ? '' : DateFormatters.date(selected), style: AppTextStyles.bodyLarge),
      ),
    );
  }
}
