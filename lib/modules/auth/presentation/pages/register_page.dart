import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/services/auth_storage.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/modules/auth/presentation/widgets/auth_logo.dart';
import 'package:sport_platform/modules/auth/presentation/widgets/register_body.dart';
import 'package:sport_platform/core/routes/app_pages.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/auth_panel_layout.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _showPassword = true;
  bool _showConfirmPassword = true;
  bool _isLoading = false;
  final _client = DioClient();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final response = await _client.post(
        ApiEndpoints.register,
        data: {
          'email': _emailController.text,
          'password': _passwordController.text,
          'confirm_password': _confirmPasswordController.text,
        },
      );
      final token = response.data['data']?['token'] as String?;
      if (token != null) {
        await AuthStorage.saveToken(token);
        await UserSession.loadFromToken(token);
      }
      if (!mounted) return;
      AppSnackbar.success(context, LocaleKeys.register_success.tr());
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => AppPages.completeProfile()),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      if (e.response?.statusCode == 409) {
        AppSnackbar.error(context, LocaleKeys.register_email_already_exists.tr());
      } else {
        AppSnackbar.error(context, LocaleKeys.register_error.tr());
      }
    } catch (error, stackTrace) {
      AppLogger.error('_RegisterPageState._onRegister', error, stackTrace);
      if (!mounted) return;
      AppSnackbar.error(context, LocaleKeys.register_error.tr());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthPanelLayout(
        header: const AuthLogo(),
        child: RegisterBody(
          formKey: _formKey,
          emailController: _emailController,
          passwordController: _passwordController,
          confirmPasswordController: _confirmPasswordController,
          showPassword: _showPassword,
          showConfirmPassword: _showConfirmPassword,
          isLoading: _isLoading,
          onRegister: _onRegister,
          onTogglePassword: () =>
              setState(() => _showPassword = !_showPassword),
          onToggleConfirmPassword: () =>
              setState(() => _showConfirmPassword = !_showConfirmPassword),
          onSignIn: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
