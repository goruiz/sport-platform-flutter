import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/shared/widgets/privacy_notice.dart';
import 'package:de_rebote/core/constants/app_constants.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/core/utils/email_rules.dart';
import 'package:de_rebote/shared/widgets/sport_text_field.dart';

/// El contenido del panel de inicio de sesión: el saludo, el correo y la contraseña, «¿Olvidaste tu contraseña?», el botón
/// de entrar y el enlace a registrarse. No guarda estado: lo lleva la página.
class LoginBody extends StatelessWidget {
  static const double _titleSize = 24;
  static const double _spinnerSize = 22;
  static const double _spinnerStroke = 2.5;

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isLoading;
  final VoidCallback onLogin;
  final VoidCallback onTogglePassword;
  final VoidCallback? onSignUp;
  final VoidCallback? onForgotPassword;

  const LoginBody({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isLoading,
    required this.onLogin,
    required this.onTogglePassword,
    this.onSignUp,
    this.onForgotPassword,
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
        Align(alignment: Alignment.centerRight, child: _buildForgotPassword(context)),
        const SizedBox(height: AppSpacing.sm),
        _buildLoginButton(context),
        const SizedBox(height: AppSpacing.md),
        _buildSignUp(context),
        const SizedBox(height: AppSpacing.md),
        const PrivacyNotice(messageKey: LocaleKeys.privacy_use_notice),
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
          child: Text(LocaleKeys.login_welcome_back.tr(), style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: _titleSize)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(LocaleKeys.login_sign_in_subtitle.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: formKey,
      child: AutofillGroup(
        child: Column(
          children: [
            SportTextField(
              controller: emailController,
              hint: LocaleKeys.login_email_hint.tr(),
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: (value) => emailIssueOf(value)?.translationKey.tr(),
            ),
            const SizedBox(height: AppSpacing.lg),
            SportTextField(
              controller: passwordController,
              hint: LocaleKeys.login_password_hint.tr(),
              icon: Icons.lock_outline,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              // Enter en el teclado inicia sesión: no hace falta buscar el botón.
              onSubmitted: (_) {
                if (!isLoading) onLogin();
              },
              suffixIcon: IconButton(
                icon: Icon(obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: context.palette.ink3),
                tooltip: LocaleKeys.login_show_hide_password.tr(),
                onPressed: onTogglePassword,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return LocaleKeys.login_password_required.tr();
                if (value.length < AppConstants.minPasswordLength.value) {
                  return LocaleKeys.login_password_too_short.tr(args: [AppConstants.minPasswordLength.asText]);
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForgotPassword(BuildContext context) {
    return TextButton(
      onPressed: onForgotPassword,
      style: TextButton.styleFrom(minimumSize: const Size(0, AppSizes.touchTarget), padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs)),
      child: Text(LocaleKeys.login_forgot_password.tr(), style: AppTextStyles.secondary.copyWith(color: context.palette.actionInk, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return SizedBox(
      height: AppSizes.button,
      child: FilledButton(
        onPressed: isLoading ? null : onLogin,
        child: isLoading
            ? SizedBox(
                width: _spinnerSize,
                height: _spinnerSize,
                child: CircularProgressIndicator(color: context.palette.onAction, strokeWidth: _spinnerStroke),
              )
            : Text(LocaleKeys.login_sign_in.tr()),
      ),
    );
  }

  Widget _buildSignUp(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(LocaleKeys.login_no_account.tr(), style: AppTextStyles.secondary.copyWith(color: context.palette.ink2)),
        TextButton(
          onPressed: onSignUp,
          style: TextButton.styleFrom(minimumSize: const Size(0, AppSizes.touchTarget)),
          child: Text(LocaleKeys.login_sign_up.tr(), style: AppTextStyles.secondary.copyWith(color: context.palette.actionInk, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
