import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/shared/widgets/privacy_notice.dart';
import 'package:de_rebote/core/constants/app_constants.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/shared/widgets/sport_text_field.dart';
import 'package:de_rebote/shared/widgets/account_age_fields.dart';

/// El contenido del panel de registro: el título, el correo, la contraseña (con sus reglas a la vista) y su confirmación, el
/// botón de crear la cuenta y el enlace a iniciar sesión. No guarda estado: lo lleva la página.
class RegisterBody extends StatelessWidget {
  static const double _titleSize = 24;
  static const double _spinnerSize = 22;
  static const double _spinnerStroke = 2.5;

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final DateTime? birthDate;
  final ValueChanged<DateTime> onBirthDateChanged;
  final bool hasGuardianConsent;
  final ValueChanged<bool> onGuardianConsentChanged;
  final bool showPassword;
  final bool showConfirmPassword;
  final bool isLoading;
  final VoidCallback onRegister;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final VoidCallback onSignIn;

  const RegisterBody({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.birthDate,
    required this.onBirthDateChanged,
    required this.hasGuardianConsent,
    required this.onGuardianConsentChanged,
    required this.showPassword,
    required this.showConfirmPassword,
    required this.isLoading,
    required this.onRegister,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(context),
        const SizedBox(height: AppSpacing.xl),
        _buildForm(context),
        const SizedBox(height: AppSpacing.xl),
        _buildRegisterButton(context),
        const SizedBox(height: AppSpacing.md),
        _buildSignIn(context),
        const SizedBox(height: AppSpacing.md),
        const PrivacyNotice(messageKey: LocaleKeys.privacy_register_notice),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(LocaleKeys.register_create_account.tr(), style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: _titleSize)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(LocaleKeys.register_sign_up_subtitle.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          SportTextField(
            controller: emailController,
            hint: LocaleKeys.register_email_hint.tr(),
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            validator: (value) {
              if (value == null || value.isEmpty) return LocaleKeys.register_email_required.tr();
              if (!value.contains('@')) return LocaleKeys.register_email_invalid.tr();
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          SportTextField(
            controller: passwordController,
            hint: LocaleKeys.register_password_hint.tr(),
            icon: Icons.lock_outline,
            obscureText: showPassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            // Las reglas se dicen antes de teclear, no solo cuando la contraseña ya fue rechazada.
            helperText: LocaleKeys.register_password_rules.tr(args: [AppConstants.minPasswordLength.asText]),
            suffixIcon: _VisibilityButton(isObscured: showPassword, onPressed: onTogglePassword),
            validator: (value) {
              if (value == null || value.isEmpty) return LocaleKeys.register_password_required.tr();
              if (value.length < AppConstants.minPasswordLength.value) {
                return LocaleKeys.register_password_too_short.tr(args: [AppConstants.minPasswordLength.asText]);
              }
              final hasUpper = RegExp(r'[A-Z]').hasMatch(value);
              final hasLower = RegExp(r'[a-z]').hasMatch(value);
              final hasDigit = RegExp(r'\d').hasMatch(value);
              final hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>\-_=+\[\]\\;`~]').hasMatch(value);
              if (!hasUpper || !hasLower || !hasDigit || !hasSpecial) return LocaleKeys.register_password_weak.tr();
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          SportTextField(
            controller: confirmPasswordController,
            hint: LocaleKeys.register_confirm_password_hint.tr(),
            icon: Icons.lock_outline,
            obscureText: showConfirmPassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!isLoading) onRegister();
            },
            suffixIcon: _VisibilityButton(isObscured: showConfirmPassword, onPressed: onToggleConfirmPassword),
            validator: (value) {
              if (value == null || value.isEmpty) return LocaleKeys.register_confirm_password_required.tr();
              if (value != passwordController.text) return LocaleKeys.register_passwords_do_not_match.tr();
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          AccountAgeFields(
            birthDate: birthDate,
            onBirthDateChanged: onBirthDateChanged,
            hasGuardianConsent: hasGuardianConsent,
            onGuardianConsentChanged: onGuardianConsentChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterButton(BuildContext context) {
    return SizedBox(
      height: AppSizes.button,
      child: FilledButton(
        onPressed: isLoading ? null : onRegister,
        child: isLoading
            ? SizedBox(
                width: _spinnerSize,
                height: _spinnerSize,
                child: CircularProgressIndicator(color: context.palette.onAction, strokeWidth: _spinnerStroke),
              )
            : Text(LocaleKeys.register_sign_up_button.tr()),
      ),
    );
  }

  Widget _buildSignIn(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(LocaleKeys.register_already_have_account.tr(), style: AppTextStyles.secondary.copyWith(color: context.palette.ink2)),
        TextButton(
          onPressed: onSignIn,
          style: TextButton.styleFrom(minimumSize: const Size(0, AppSizes.touchTarget)),
          child: Text(LocaleKeys.register_sign_in_link.tr(), style: AppTextStyles.secondary.copyWith(color: context.palette.actionInk, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

/// El ojo de un campo de contraseña: mostrarla u ocultarla.
class _VisibilityButton extends StatelessWidget {
  final bool isObscured;
  final VoidCallback onPressed;

  const _VisibilityButton({required this.isObscured, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: context.palette.ink3),
      tooltip: LocaleKeys.login_show_hide_password.tr(),
      onPressed: onPressed,
    );
  }
}
