import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_rule.dart';

/// El título de una sección del formulario («Grupos», «Eliminatorias»…), con una línea fina debajo.
class RuleSectionTitle extends StatelessWidget {
  final String text;

  const RuleSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: palette.line))),
      child: Text(text, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
    );
  }
}

/// Un texto de ayuda bajo un campo.
class RuleHint extends StatelessWidget {
  final String text;

  const RuleHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.caption.copyWith(color: context.palette.ink3));
}

/// Un campo de número entero de una regla. [validator] dice qué está mal; [serverError] es lo que el backend rechazó.
class RuleNumberField extends StatelessWidget {
  final FormatRule rule;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final String? serverError;

  const RuleNumberField({super.key, required this.rule, required this.controller, required this.validator, this.serverError});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: AppInputDecoration.standard(rule.labelKey.tr()).copyWith(errorText: serverError, errorMaxLines: 3),
      validator: validator,
    );
  }
}

/// Una regla de sí o no, con su explicación debajo. [serverError] es lo que el backend rechazó de ella.
class RuleSwitch extends StatelessWidget {
  final FormatRule rule;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? hint;
  final String? serverError;

  const RuleSwitch({super.key, required this.rule, required this.value, required this.onChanged, this.hint, this.serverError});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(rule.labelKey.tr()),
          subtitle: hint == null ? null : Text(hint!),
          value: value,
          onChanged: onChanged,
        ),
        if (serverError != null) Text(serverError!, style: AppTextStyles.caption.copyWith(color: palette.liveInk)),
      ],
    );
  }
}
