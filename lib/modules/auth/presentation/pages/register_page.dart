import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/utils/app_logger.dart';
import 'package:de_rebote/core/network/api_endpoints.dart';
import 'package:de_rebote/core/network/dio_client.dart';
import 'package:de_rebote/core/services/auth_storage.dart';
import 'package:de_rebote/core/services/user_session.dart';
import 'package:de_rebote/modules/auth/presentation/widgets/auth_logo.dart';
import 'package:de_rebote/modules/auth/presentation/widgets/register_body.dart';
import 'package:de_rebote/core/routes/app_pages.dart';
import 'package:de_rebote/shared/widgets/app_snackbar.dart';
import 'package:de_rebote/shared/widgets/auth_panel_layout.dart';
import 'package:de_rebote/core/utils/birth_date_rules.dart';
import 'package:de_rebote/core/utils/account_age_rules.dart';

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
  DateTime? _birthDate;
  bool _hasGuardianConsent = false;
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
          // El formulario ya exige la fecha; el backend rechaza la cuenta sin ella.
          'birthDate': formatBirthDateForApi(_birthDate!),
          if (needsGuardianConsent(_birthDate!, today: DateTime.now())) 'guardianConsent': _hasGuardianConsent,
        },
      );
      final token = response.data['data']?['token'] as String?;
      if (token != null) {
        await AuthStorage.saveToken(token);
        await UserSession.loadFromToken(token);
        await _rememberBirthDate();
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

  /// El token no trae la fecha de nacimiento: se guarda en la sesión para que el perfil no la vuelva a pedir.
  Future<void> _rememberBirthDate() async {
    final user = UserSession.current;
    if (user != null) await UserSession.update(user.withPersonalData(birthDate: _birthDate));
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
          birthDate: _birthDate,
          onBirthDateChanged: (date) => setState(() => _birthDate = date),
          hasGuardianConsent: _hasGuardianConsent,
          onGuardianConsentChanged: (checked) => setState(() => _hasGuardianConsent = checked),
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
