import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/modules/auth/data/datasource/login_service.dart';
import 'package:de_rebote/modules/auth/domain/enums/login_failure.dart';
import 'package:de_rebote/modules/auth/presentation/pages/register_page.dart';
import 'package:de_rebote/modules/auth/presentation/pages/password_recovery_page.dart';
import 'package:de_rebote/modules/auth/presentation/widgets/auth_logo.dart';
import 'package:de_rebote/modules/auth/presentation/widgets/login_body.dart';
import 'package:de_rebote/core/routes/app_pages.dart';
import 'package:de_rebote/shared/widgets/app_snackbar.dart';
import 'package:de_rebote/shared/widgets/auth_panel_layout.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  final _loginService = LoginService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _loginService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => AppPages.home()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, LoginFailure.fromException(e).translationKey.tr());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthPanelLayout(
        header: const AuthLogo(),
        child: LoginBody(
          formKey: _formKey,
          emailController: _emailController,
          passwordController: _passwordController,
          obscurePassword: _obscurePassword,
          isLoading: _isLoading,
          onLogin: _onLogin,
          onTogglePassword: () => setState(() => _obscurePassword = !_obscurePassword),
          onSignUp: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterPage())),
          onForgotPassword: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ForgotPasswordPage())),
        ),
      ),
    );
  }
}
