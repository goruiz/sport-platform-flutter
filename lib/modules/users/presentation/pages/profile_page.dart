import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/routes/app_pages.dart';
import 'package:de_rebote/core/constants/app_constants.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/di/service_locator.dart';
import 'package:de_rebote/core/models/user_entity.dart';
import 'package:de_rebote/core/modules/menu_item_model.dart';
import 'package:de_rebote/core/services/user_session.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/core/utils/app_logger.dart';
import 'package:de_rebote/core/utils/date_formatters.dart';
import 'package:de_rebote/modules/players/data/datasource/players_service.dart';
import 'package:de_rebote/modules/rankings/data/datasource/player_stats_service.dart';
import 'package:de_rebote/modules/users/data/datasource/image_picker_photo_picker.dart';
import 'package:de_rebote/modules/users/data/datasource/player_photo_service.dart';
import 'package:de_rebote/modules/users/domain/profile_photo_picker.dart';
import 'package:de_rebote/modules/users/domain/repositories/i_user_profile_repository.dart';
import 'package:de_rebote/modules/users/presentation/pages/change_password_page.dart';
import 'package:de_rebote/modules/users/presentation/pages/complete_profile_page.dart';
import 'package:de_rebote/modules/users/presentation/pages/delete_account_page.dart';
import 'package:de_rebote/modules/users/presentation/providers/profile_photo_notifier.dart';
import 'package:de_rebote/modules/users/presentation/providers/profile_summary_notifier.dart';
import 'package:de_rebote/modules/users/presentation/widgets/profile_avatar.dart';
import 'package:de_rebote/modules/users/presentation/widgets/profile_data_notice.dart';
import 'package:de_rebote/modules/users/presentation/widgets/profile_photo_sheet.dart';
import 'package:de_rebote/modules/users/presentation/widgets/profile_section.dart';
import 'package:de_rebote/modules/users/presentation/widgets/profile_stats_section.dart';
import 'package:de_rebote/modules/users/presentation/widgets/theme_mode_row.dart';
import 'package:de_rebote/shared/enums/app_language.dart';
import 'package:de_rebote/shared/widgets/app_snackbar.dart';
import 'package:de_rebote/shared/widgets/language_sheet.dart';
import 'package:de_rebote/shared/widgets/logout_flow.dart';
import 'package:de_rebote/shared/widgets/screen_header.dart';

/// El perfil: quién es el usuario, sus números, sus datos, sus preferencias (tema e idioma) y las acciones de su cuenta
/// (cambiar la contraseña, cerrar sesión, eliminarla). El equipo ya no se ve aquí: vive en la pantalla Equipo.
class ProfilePage extends StatefulWidget {
  final MenuItemModel item;

  const ProfilePage({super.key, required this.item});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const double _nameSize = 24;

  late final Future<void> _sessionLoaded;
  late final ProfileSummaryNotifier _summary;
  late final ProfilePhotoNotifier _photo;

  @override
  void initState() {
    super.initState();
    _sessionLoaded = UserSession.loadFromStorage();
    unawaited(_readPersonalData());
    _summary = ProfileSummaryNotifier(
      playersService: getIt<PlayersService>(),
      playerStatsService: getIt<PlayerStatsService>(),
    )..load();
    _photo = ProfilePhotoNotifier(
      service: getIt<PlayerPhotoService>(),
      picker: ImagePickerPhotoPicker(),
    );
  }

  @override
  void dispose() {
    _summary.dispose();
    _photo.dispose();
    super.dispose();
  }

  /// El género y la fecha de nacimiento no vienen en el token con que se inició la sesión: se leen de la cuenta para
  /// mostrarlos. Si no hay conexión, esas dos filas quedan con un guion hasta la próxima vez.
  Future<void> _readPersonalData() async {
    await _sessionLoaded;
    try {
      final account = await getIt<IUserProfileRepository>().getCurrentAccount();
      await UserSession.mergePersonalData(account);
      if (mounted) setState(() {});
    } catch (error) {
      AppLogger.warning('_ProfilePageState._readPersonalData', error);
    }
  }

  /// Pregunta qué hacer con la foto (tomarla, elegirla o quitarla), lo hace y avisa cómo terminó.
  Future<void> _changePhoto() async {
    final action = await showProfilePhotoSheet(
      context,
      hasPhoto: _summary.player?.profilePhotoUrl?.isNotEmpty ?? false,
    );
    if (action == null) return;
    final outcome = switch (action) {
      ProfilePhotoAction.takePhoto => await _photo.choose(PhotoSource.camera),
      ProfilePhotoAction.chooseFromGallery => await _photo.choose(PhotoSource.gallery),
      ProfilePhotoAction.remove => await _photo.remove(),
    };
    if (!mounted) return;
    final updatedPlayer = outcome.player;
    if (updatedPlayer != null) _summary.replacePlayer(updatedPlayer);
    final messageKey = outcome.messageKey;
    if (messageKey == null) return;
    outcome.isSuccess
        ? AppSnackbar.success(context, messageKey.tr())
        : AppSnackbar.error(context, messageKey.tr(args: [AppConstants.profilePhotoMaxMegabytes.asText]));
  }

  Future<void> _editProfile() async {
    final updated = await Navigator.of(context).push<UserEntity>(
      MaterialPageRoute(
        builder: (_) => const CompleteProfilePage(editing: true),
      ),
    );
    if (!mounted || updated == null) return;
    setState(() {});
    AppSnackbar.success(context, LocaleKeys.profile_save_success.tr());
  }

  /// El aviso de que falta la fecha de nacimiento abre el formulario del perfil; si guardó, se vuelve a leer el resumen (el
  /// backend juzga de nuevo con los datos nuevos).
  Future<void> _editProfileAndRefresh() async {
    await _editProfile();
    if (mounted) await _summary.load();
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(title: widget.item.localizedName),
          Expanded(
            child: FutureBuilder<void>(
              future: _sessionLoaded,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final user = UserSession.current;
                if (user == null) {
                  return Center(
                    child: Text(LocaleKeys.mobile_profile_load_error.tr(), style: AppTextStyles.bodyMuted.copyWith(color: context.palette.ink2)),
                  );
                }
                return _buildContent(user);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(UserEntity user) {
    return RefreshIndicator(
      onRefresh: _summary.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.listBottom),
        children: [
          _buildHeader(user),
          // Sin fecha de nacimiento no se puede jugar en las categorías con edad mínima: se avisa arriba, donde se ve primero.
          if (user.birthDate == null) ...[
            const SizedBox(height: AppSpacing.lg),
            ProfileDataNotice(onComplete: _editProfileAndRefresh),
          ],
          const SizedBox(height: AppSpacing.xl),
          _buildStats(),
          _buildPersonalData(user),
          const SizedBox(height: AppSpacing.xl),
          _buildPreferences(),
          const SizedBox(height: AppSpacing.xl),
          _buildAccount(),
        ],
      ),
    );
  }

  /// Quién es: su foto (que se cambia desde aquí si ya tiene perfil de jugador), su nombre y su correo.
  Widget _buildHeader(UserEntity user) {
    return ListenableBuilder(
      listenable: Listenable.merge([_summary, _photo]),
      builder: (context, _) {
        final palette = context.palette;
        final name = user.fullName.isEmpty ? LocaleKeys.mobile_profile_incomplete.tr() : user.fullName;
        return Column(
          children: [
            ProfileAvatar(
              name: name,
              photoUrl: _summary.player?.profilePhotoUrl,
              isBusy: _photo.isWorking,
              // Sin jugador (la cuenta aún no lo tiene o no se pudo leer) no hay dónde guardar la foto.
              onTap: _summary.player == null ? null : _changePhoto,
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(name, textAlign: TextAlign.center, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: _nameSize)),
            ),
            if (user.email?.isNotEmpty ?? false) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(user.email!, textAlign: TextAlign.center, style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
            ],
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(onPressed: _editProfile, icon: const Icon(Icons.edit_outlined), label: Text(LocaleKeys.mobile_profile_edit.tr())),
          ],
        );
      },
    );
  }

  /// Sus números, si tiene un equipo; cada estado dice si carga, falló o está vacío.
  Widget _buildStats() {
    return ListenableBuilder(
      listenable: _summary,
      builder: (context, _) {
        if (!_summary.hasTeam) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileStatsSection(status: _summary.statsStatus, stats: _summary.totalStats, onRetry: _summary.load),
            const SizedBox(height: AppSpacing.xl),
          ],
        );
      },
    );
  }

  Widget _buildPersonalData(UserEntity user) {
    return ProfileSection(
      title: LocaleKeys.mobile_profile_section_data.tr(),
      children: [
        ProfileInfoRow(icon: Icons.person_outline, label: LocaleKeys.mobile_profile_username.tr(), value: user.username),
        ProfileInfoRow(icon: Icons.people_outline, label: LocaleKeys.mobile_profile_gender.tr(), value: user.gender?.translationKey.tr()),
        ProfileInfoRow(
          icon: Icons.cake_outlined,
          label: LocaleKeys.mobile_profile_birth_date.tr(),
          value: user.birthDate == null ? null : DateFormatters.date(user.birthDate!),
          isRequired: true,
        ),
      ],
    );
  }

  Widget _buildPreferences() {
    final language = AppLanguage.fromCode(context.locale.languageCode);
    return ProfileSection(
      title: LocaleKeys.mobile_profile_section_preferences.tr(),
      children: [
        const ThemeModeRow(),
        ProfileActionRow(
          icon: Icons.language,
          label: LocaleKeys.mobile_profile_language.tr(),
          value: '${language.flag}  ${language.nativeName}',
          onTap: () => showLanguageSheet(context),
        ),
        ProfileActionRow(
          icon: Icons.privacy_tip_outlined,
          label: LocaleKeys.privacy_title.tr(),
          onTap: () => _open(AppPages.privacyPolicy()),
        ),
      ],
    );
  }

  /// Cambiar la contraseña y salir van juntas; eliminar la cuenta, aparte y en rojo, porque no se deshace.
  Widget _buildAccount() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileSection(
          title: LocaleKeys.mobile_profile_section_account.tr(),
          children: [
            ProfileActionRow(
              icon: Icons.lock_reset_outlined,
              label: LocaleKeys.account_change_password_title.tr(),
              onTap: () => _open(const ChangePasswordPage()),
            ),
            ProfileActionRow(icon: Icons.logout, label: LocaleKeys.logout_button.tr(), showsChevron: false, onTap: () => confirmAndLogOut(context)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ProfileSection(
          children: [
            ProfileActionRow(
              icon: Icons.delete_outline,
              label: LocaleKeys.account_delete_title.tr(),
              color: context.palette.liveInk,
              showsChevron: false,
              onTap: () => _open(const DeleteAccountPage()),
            ),
          ],
        ),
      ],
    );
  }
}
