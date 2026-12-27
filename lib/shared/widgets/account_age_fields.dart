import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/config/app_config.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/services/external_launcher.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/core/utils/account_age_rules.dart';
import 'package:de_rebote/core/utils/birth_date_rules.dart';
import 'package:de_rebote/shared/widgets/birth_date_field.dart';

/// La fecha de nacimiento de quien va a tener una cuenta y, si por su edad hace falta, la casilla con la que declara
/// tener la autorización de su representante.
///
/// La pantalla es dueña de los dos valores; este widget solo los dibuja y avisa.
class AccountAgeFields extends StatelessWidget {
  final DateTime? birthDate;
  final ValueChanged<DateTime> onBirthDateChanged;
  final bool hasGuardianConsent;
  final ValueChanged<bool> onGuardianConsentChanged;

  /// Si la casilla se ofrece cuando la edad la exige. Quien ya la dio antes no la vuelve a ver.
  final bool asksGuardianConsent;

  /// Lo que el backend dijo de la fecha, ya traducido.
  final String? serverError;

  /// El día de hoy. Solo se pasa en las pruebas.
  final DateTime? today;

  const AccountAgeFields({
    super.key,
    required this.birthDate,
    required this.onBirthDateChanged,
    required this.hasGuardianConsent,
    required this.onGuardianConsentChanged,
    this.asksGuardianConsent = true,
    this.serverError,
    this.today,
  });

  bool get _showsConsent =>
      asksGuardianConsent &&
      birthDate != null &&
      needsGuardianConsent(birthDate!, today: dateOnly(today ?? DateTime.now()));

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BirthDateField(value: birthDate, onChanged: onBirthDateChanged, serverError: serverError, today: today),
        if (_showsConsent) ...[
          const SizedBox(height: AppSpacing.md),
          _buildConsent(context),
        ],
      ],
    );
  }

  Widget _buildConsent(BuildContext context) {
    final palette = context.palette;
    return FormField<bool>(
      key: ValueKey('guardian-consent-$hasGuardianConsent'),
      initialValue: hasGuardianConsent,
      validator: (checked) => checked == true ? null : LocaleKeys.profile_guardian_consent_missing.tr(),
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxListTile(
            value: hasGuardianConsent,
            onChanged: (checked) => onGuardianConsentChanged(checked ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            isError: state.hasError,
            title: Text(
              LocaleKeys.profile_guardian_consent.tr(),
              style: AppTextStyles.secondary.copyWith(color: palette.ink),
            ),
            subtitle: Text(
              state.errorText ?? LocaleKeys.profile_guardian_consent_hint.tr(),
              style: AppTextStyles.caption.copyWith(color: state.hasError ? palette.liveInk : palette.ink3),
            ),
          ),
          TextButton(
            onPressed: () => ExternalLauncher.open(Uri.parse(AppConfig.guardianConsentFormUrl)),
            style: TextButton.styleFrom(minimumSize: const Size(0, AppSizes.touchTarget)),
            child: Text(
              LocaleKeys.profile_guardian_consent_form.tr(),
              style: AppTextStyles.caption.copyWith(color: palette.actionInk, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
