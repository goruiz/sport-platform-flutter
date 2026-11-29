import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/constants/app_constants.dart';
import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/services/auth_storage.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/modules/auth/presentation/widgets/auth_logo.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/auth_panel_layout.dart';
import 'package:sport_platform/shared/widgets/sport_text_field.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _client = DioClient();
  bool _isLoading = false;
  bool _requestSubmitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _requestReset() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _client.post(
        ApiEndpoints.forgotPassword,
        data: {'email': _emailController.text.trim()},
      );
      if (!mounted) return;
      setState(() => _requestSubmitted = true);
    } on DioException {
      if (!mounted) return;
      AppSnackbar.error(context, LocaleKeys.login_recovery_error.tr());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _RecoveryScaffold(
      title: LocaleKeys.login_recovery_title.tr(),
      subtitle: LocaleKeys.login_recovery_subtitle.tr(),
      child: _requestSubmitted
          ? Text(
              LocaleKeys.login_recovery_sent.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(color: context.palette.ink),
            )
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  SportTextField(
                    controller: _emailController,
                    hint: LocaleKeys.login_email_hint.tr(),
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 22),
                  _PrimaryButton(
                    label: LocaleKeys.login_recovery_send.tr(),
                    isLoading: _isLoading,
                    onPressed: _requestReset,
                  ),
                ],
              ),
            ),
    );
  }
}

class ResetPasswordPage extends StatefulWidget {
  final String token;
  final VoidCallback onCompleted;
  final VoidCallback onBack;

  const ResetPasswordPage({
    super.key,
    required this.token,
    required this.onCompleted,
    required this.onBack,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _client = DioClient();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _client.post(
        ApiEndpoints.resetPassword,
        data: {'token': widget.token, 'newPassword': _passwordController.text},
      );
      await AuthStorage.clearToken();
      await UserSession.clear();
      if (!mounted) return;
      AppSnackbar.success(context, LocaleKeys.login_reset_success.tr());
      widget.onCompleted();
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      final fieldErrors = data is Map<String, dynamic> ? data['data'] : null;
      final tokenError =
          fieldErrors is Map<String, dynamic> &&
          fieldErrors['token'] == 'INVALID_OR_EXPIRED';
      AppSnackbar.error(
        context,
        (tokenError
                ? LocaleKeys.login_reset_token_invalid
                : LocaleKeys.login_reset_error)
            .tr(),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _RecoveryScaffold(
      title: LocaleKeys.login_reset_title.tr(),
      subtitle: LocaleKeys.login_reset_subtitle.tr(),
      onBack: widget.onBack,
      child: widget.token.isEmpty
          ? Text(
              LocaleKeys.login_reset_token_invalid.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(color: context.palette.ink),
            )
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  SportTextField(
                    controller: _passwordController,
                    hint: LocaleKeys.login_new_password_hint.tr(),
                    icon: Icons.lock_outline,
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: context.palette.ink3,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    validator: _validatePassword,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SportTextField(
                    controller: _confirmPasswordController,
                    hint: LocaleKeys.login_confirm_password_hint.tr(),
                    icon: Icons.lock_reset_outlined,
                    obscureText: _obscureConfirmation,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmation
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: context.palette.ink3,
                        size: 20,
                      ),
                      onPressed: () => setState(
                        () => _obscureConfirmation = !_obscureConfirmation,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return LocaleKeys.login_password_required.tr();
                      }
                      if (value != _passwordController.text) {
                        return LocaleKeys.login_passwords_do_not_match.tr();
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  _PrimaryButton(
                    label: LocaleKeys.login_reset_password.tr(),
                    isLoading: _isLoading,
                    onPressed: _resetPassword,
                  ),
                ],
              ),
            ),
    );
  }
}

class _RecoveryScaffold extends StatelessWidget {
  static const double _titleSize = 24;

  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onBack;

  const _RecoveryScaffold({
    required this.title,
    required this.subtitle,
    required this.child,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      body: AuthPanelLayout(
        header: const AuthLogo(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: _titleSize)),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(subtitle, style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
            const SizedBox(height: AppSpacing.xl),
            child,
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              style: TextButton.styleFrom(minimumSize: const Size(0, AppSizes.touchTarget)),
              child: Text(LocaleKeys.login_back_to_login.tr(), style: AppTextStyles.secondary.copyWith(color: palette.actionInk, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const _PrimaryButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: context.palette.onAction,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

String? _validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return LocaleKeys.login_email_required.tr();
  }
  if (!value.contains('@')) return LocaleKeys.login_email_invalid.tr();
  return null;
}

String? _validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return LocaleKeys.login_password_required.tr();
  }
  if (value.length < AppConstants.minPasswordLength.value) {
    return LocaleKeys.login_password_too_short.tr(args: [AppConstants.minPasswordLength.asText]);
  }
  if (value.length > AppConstants.maxPasswordLength.value) {
    return LocaleKeys.login_password_too_long.tr(args: [AppConstants.maxPasswordLength.asText]);
  }
  return null;
}
