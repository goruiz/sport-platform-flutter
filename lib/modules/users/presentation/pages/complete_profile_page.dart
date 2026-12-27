import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/utils/app_logger.dart';
import 'package:de_rebote/core/di/service_locator.dart';
import 'package:de_rebote/core/services/user_session.dart';
import 'package:de_rebote/core/routes/app_pages.dart';
import 'package:de_rebote/core/models/gender.dart';
import 'package:de_rebote/core/utils/name_rules.dart';
import 'package:de_rebote/core/utils/account_age_rules.dart';
import 'package:de_rebote/core/models/user_entity.dart';
import 'package:de_rebote/modules/users/domain/entities/user_profile_update.dart';
import 'package:de_rebote/modules/users/domain/profile_field_errors.dart';
import 'package:de_rebote/modules/users/domain/repositories/i_user_profile_repository.dart';
import 'package:de_rebote/modules/auth/presentation/widgets/auth_logo.dart';
import 'package:de_rebote/modules/users/presentation/widgets/complete_profile_body.dart';
import 'package:de_rebote/shared/widgets/app_snackbar.dart';
import 'package:de_rebote/shared/widgets/auth_panel_layout.dart';

class CompleteProfilePage extends StatefulWidget {
  final bool editing;

  const CompleteProfilePage({super.key, this.editing = false});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final IUserProfileRepository _profileRepository =
      getIt<IUserProfileRepository>();
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _secondLastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  Gender? _gender;
  DateTime? _birthDate;
  // La fecha que la cuenta ya tiene guardada: con ella no se vuelve a pedir la autorización.
  DateTime? _savedBirthDate;
  bool _hasGuardianConsent = false;
  ProfileFieldErrors _fieldErrors = ProfileFieldErrors.none;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = UserSession.current;
    _firstNameController.text = user?.firstName ?? '';
    _middleNameController.text = user?.middleName ?? '';
    _lastNameController.text = user?.lastName ?? '';
    _secondLastNameController.text = user?.secondLastName ?? '';
    _usernameController.text = user?.username ?? '';
    _gender = user?.gender;
    _birthDate = user?.birthDate;
    _savedBirthDate = user?.birthDate;
    if (widget.editing) _fillMissingPersonalData();
  }

  /// El token con que se inició la sesión no trae el género ni la fecha de nacimiento: al editar se leen de la cuenta, y
  /// solo se rellenan los que aún no tienen valor (lo que la persona ya eligió mientras tanto no se pisa). Si la lectura
  /// falla, el formulario queda vacío en esos dos campos y se completan a mano.
  Future<void> _fillMissingPersonalData() async {
    if (_gender != null && _birthDate != null) return;
    final UserEntity account;
    try {
      account = await _profileRepository.getCurrentAccount();
    } catch (error) {
      AppLogger.warning('_CompleteProfilePageState._fillMissingPersonalData', error);
      return;
    }
    if (!mounted) return;
    setState(() {
      _gender ??= account.gender;
      _birthDate ??= account.birthDate;
      _savedBirthDate ??= account.birthDate;
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _secondLastNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final updatedUser =
          await _profileRepository.updateProfile(_buildProfileUpdate());
      await UserSession.update(updatedUser);
      if (!mounted) return;
      if (widget.editing) {
        Navigator.of(context).pop(updatedUser);
        return;
      }
      AppSnackbar.success(context, LocaleKeys.profile_save_success.tr());
      _navigateToHome();
    } catch (error) {
      if (!mounted) return;
      _showSaveFailure(error);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Un género o una fecha que el backend rechazó se explica bajo su campo; cualquier otro fallo, con el aviso general.
  void _showSaveFailure(Object error) {
    final fieldErrors = ProfileFieldErrors.fromException(error);
    if (fieldErrors.isEmpty) {
      AppSnackbar.error(context, LocaleKeys.profile_save_error.tr());
      return;
    }
    setState(() => _fieldErrors = fieldErrors);
  }

  UserProfileUpdate _buildProfileUpdate() => UserProfileUpdate(
        firstName: normalizePersonName(_firstNameController.text),
        middleName: _optionalText(_middleNameController),
        lastName: normalizePersonName(_lastNameController.text),
        secondLastName: _optionalText(_secondLastNameController),
        username: _usernameController.text.trim(),
        gender: _gender,
        birthDate: _birthDate,
        guardianConsent: _declaresGuardianConsent,
      );

  /// Se pide al decir una fecha nueva, o cuando el backend responde que la cuenta aún no la tiene.
  bool get _asksGuardianConsent =>
      _birthDate != _savedBirthDate || _fieldErrors.birthDate == ProfileDataError.guardianConsentRequired;

  bool get _declaresGuardianConsent =>
      _asksGuardianConsent &&
      _hasGuardianConsent &&
      _birthDate != null &&
      needsGuardianConsent(_birthDate!, today: DateTime.now());

  String? _optionalText(TextEditingController controller) {
    final text = normalizePersonName(controller.text);
    return text.isEmpty ? null : text;
  }

  void _onSkip() {
    AppSnackbar.info(context, LocaleKeys.profile_skip_info.tr());
    _navigateToHome();
  }

  void _navigateToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => AppPages.home()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthPanelLayout(
        header: const AuthLogo(),
        child: CompleteProfileBody(
          formKey: _formKey,
          firstNameController: _firstNameController,
          middleNameController: _middleNameController,
          lastNameController: _lastNameController,
          secondLastNameController: _secondLastNameController,
          usernameController: _usernameController,
          gender: _gender,
          onGenderChanged: (gender) => setState(() {
            _gender = gender;
            _fieldErrors = ProfileFieldErrors(birthDate: _fieldErrors.birthDate);
          }),
          birthDate: _birthDate,
          onBirthDateChanged: (date) => setState(() {
            _birthDate = date;
            _fieldErrors = ProfileFieldErrors(gender: _fieldErrors.gender);
          }),
          hasGuardianConsent: _hasGuardianConsent,
          onGuardianConsentChanged: (checked) => setState(() => _hasGuardianConsent = checked),
          asksGuardianConsent: _asksGuardianConsent,
          genderServerError: _fieldErrors.gender?.translationKey.tr(),
          birthDateServerError: _fieldErrors.birthDate?.translationKey.tr(),
          isLoading: _isLoading,
          onSubmit: _onSubmit,
          onSkip: widget.editing ? null : _onSkip,
          editing: widget.editing,
        ),
      ),
    );
  }
}
