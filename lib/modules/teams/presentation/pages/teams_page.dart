import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_button_styles.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/modules/players/presentation/pages/join_team_page.dart';
import 'package:sport_platform/modules/players/presentation/utils/category_refusal.dart';
import 'package:sport_platform/modules/reports/presentation/providers/reports_notifier.dart';
import 'package:sport_platform/modules/reports/presentation/widgets/team_performance_view.dart';
import 'package:sport_platform/modules/teams/data/datasource/teams_service.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/modules/teams/data/providers/active_team_notifier.dart';
import 'package:sport_platform/modules/teams/data/providers/team_roster_actions.dart';
import 'package:sport_platform/modules/teams/domain/team_members.dart';
import 'package:sport_platform/modules/teams/domain/team_roster.dart';
import 'package:sport_platform/modules/teams/domain/team_roster_rules.dart';
import 'package:sport_platform/modules/teams/presentation/enums/team_section.dart';
import 'package:sport_platform/modules/teams/presentation/widgets/team_header_card.dart';
import 'package:sport_platform/modules/teams/presentation/widgets/team_invite_sheet.dart';
import 'package:sport_platform/modules/teams/presentation/widgets/team_player_row.dart';
import 'package:sport_platform/modules/teams/presentation/widgets/team_selector_row.dart';
import 'package:sport_platform/modules/users/data/providers/account_capabilities_notifier.dart';
import 'package:sport_platform/modules/users/domain/enums/account_capability.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/category_eligibility_notice.dart';
import 'package:sport_platform/shared/widgets/confirmation_dialog.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/scope_segmented.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

/// El equipo del jugador: sus datos, su plantilla y, en «Rendimiento», cómo le va (lo que antes era la pantalla Reportes). El
/// dirigente del equipo puede además invitar jugadores y sacarlos de la plantilla.
/// Con varios equipos (uno por organización) se elige entre ellos en una fila de fichas y el elegido pasa a ser el equipo
/// activo de toda la app.
class TeamsPage extends StatefulWidget {
  final MenuItemModel item;

  /// La sección con la que abre; «Reportes» (una opción de menú anterior) abre directo en el rendimiento.
  final TeamSection initialSection;

  const TeamsPage({super.key, required this.item, this.initialSection = TeamSection.squad});

  @override
  State<TeamsPage> createState() => _TeamsPageState();
}

class _TeamsPageState extends State<TeamsPage> {
  static const int _skeletonBlocks = 3;
  static const double _skeletonBlockHeight = 96;

  /// El equipo que se ve aquí es el activo de TODA la app: elegirlo en el selector cambia también el inicio, los partidos,
  /// los torneos y el rendimiento.
  final _activeTeam = getIt<ActiveTeamNotifier>();

  /// Lo que la cuenta puede hacer además de lo básico: lo de invitar y sacar jugadores solo lo ofrece al dirigente.
  final _capabilities = getIt<AccountCapabilitiesNotifier>();
  late final _rosterActions = TeamRosterActions(getIt<PlayersService>());

  late Future<PlayerTeams?> _teamsData;
  late TeamSection _section = widget.initialSection;
  bool _isLeaving = false;

  /// Una invitación o una salida del equipo en curso: mientras dura no se ofrece otra.
  bool _isChangingRoster = false;

  /// El rendimiento se lee la primera vez que se abre esa sección, no al entrar a la pantalla: se arma con todos los
  /// partidos del equipo y las estadísticas de cada torneo, y quien solo mira la plantilla no lo necesita.
  ReportsNotifier? _performance;

  @override
  void initState() {
    super.initState();
    _teamsData = _loadTeamsData();
    // No bloquea la plantilla: la acción del dirigente aparece cuando llega la respuesta (la pantalla escucha al notifier).
    unawaited(_capabilities.ensureLoaded());
    if (_section == TeamSection.performance) _performance = _createPerformance();
  }

  @override
  void dispose() {
    _performance?.dispose();
    super.dispose();
  }

  /// Lee al jugador y, de cada uno de sus equipos, el equipo y su plantilla, todos a la vez: cambiar de equipo es
  /// instantáneo, sin esperar a otra lectura.
  Future<PlayerTeams?> _loadTeamsData() async {
    final player = await getIt<PlayersService>().getCurrent();
    // Aun sin equipos se anota: así la app se entera de que el jugador ya no tiene ninguno (acaba de abandonar el último).
    await _activeTeam.sync(player);
    final memberships = player?.allTeams ?? const <PlayerTeam>[];
    if (player == null || memberships.isEmpty) return null;

    // `allTeams` ya viene del equipo al que entró más recientemente al más antiguo: ese es el orden del selector.
    final rosters = (await Future.wait(memberships.map(_loadRoster))).whereType<TeamRoster>().toList();
    if (rosters.isEmpty) return null;

    final data = PlayerTeams(player: player, rosters: rosters);
    // Un equipo que ya no existe no se muestra: si era el activo, pasa a serlo el primero que sí.
    if (!data.teamIds.contains(_activeTeam.activeTeamId)) _activeTeam.select(data.teamIds.first);
    return data;
  }

  /// Su equipo por id, no la lista de todos los que la app puede ver. Null si el equipo ya no existe.
  Future<TeamRoster?> _loadRoster(PlayerTeam membership) async {
    final results = await Future.wait<dynamic>([
      getIt<TeamsService>().getById(membership.teamId),
      getIt<PlayersService>().getByTeamId(membership.teamId),
    ]);
    final team = results[0] as TeamModel?;
    if (team == null) return null;
    return TeamRoster(
      team: team,
      isCaptain: membership.isCaptain,
      cannotPlay: membership.cannotPlay,
      categoryIssue: membership.categoryIneligibility,
      members: sortCaptainFirst(results[1] as List<PlayerModel>),
    );
  }

  Future<void> _reload() async {
    // Con llaves: un `setState` cuyo callback devuelve el Future (la forma con flecha) falla en modo debug.
    setState(() {
      _teamsData = _loadTeamsData();
    });
    unawaited(_capabilities.refresh());
    unawaited(_performance?.load());
    await _teamsData;
  }

  void _selectTeam(String teamId) {
    setState(() => _activeTeam.select(teamId));
  }

  void _selectSection(TeamSection section) {
    setState(() {
      _section = section;
      if (section == TeamSection.performance) _performance ??= _createPerformance();
    });
  }

  ReportsNotifier _createPerformance() => ReportsNotifier(
        playersService: getIt(),
        matchesService: getIt(),
        playerStatsService: getIt(),
        activeTeam: getIt(),
      )..load();

  /// El aviso de «no puedes jugar» solo pide datos del perfil: se abre el formulario y, si guardó, se vuelve a leer todo (el
  /// backend juzga de nuevo con los datos nuevos).
  Future<void> _completeProfile() async {
    final saved = await openProfileEditor(context);
    if (saved && mounted) await _reload();
  }

  Future<void> _joinWithCode() async {
    final joined = await JoinTeamPage.open(context);
    if (joined && mounted) await _reload();
  }

  /// Pide confirmación y saca al jugador de ese equipo (los demás se quedan); después la pantalla vuelve a leerse: con
  /// otros equipos muestra los que queden, y sin ninguno queda como la de quien no tiene equipo (con la opción de entrar
  /// con un código).
  Future<void> _leaveTeam(PlayerModel player, TeamRoster roster) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: LocaleKeys.mobile_teams_leave_title.tr(args: [roster.team.name]),
      content: _leaveMessage(isCaptain: roster.isCaptain),
      confirmLabel: LocaleKeys.mobile_teams_leave_confirm.tr(),
      cancelLabel: LocaleKeys.common_cancel.tr(),
    );
    if (!confirmed || !mounted) return;
    setState(() => _isLeaving = true);
    try {
      await getIt<PlayersService>().removeFromTeam(player.id, teamId: roster.team.id);
    } catch (error, stackTrace) {
      AppLogger.error('_TeamsPageState._leaveTeam', error, stackTrace);
      if (mounted) {
        setState(() => _isLeaving = false);
        AppSnackbar.error(context, LocaleKeys.mobile_teams_leave_error.tr());
      }
      return;
    }
    if (!mounted) return;
    setState(() => _isLeaving = false);
    AppSnackbar.success(context, LocaleKeys.mobile_teams_leave_success.tr());
    await _reload();
  }

  /// El dirigente invita por correo. La persona entra cuando acepta, así que la plantilla no cambia y no hay que releerla.
  Future<void> _inviteToTeam(TeamRoster roster) async {
    final invitedEmail = await TeamInviteSheet.show(
      context: context,
      teamName: roster.team.name,
      onSend: (email) => _rosterActions.invite(teamId: roster.team.id, email: email),
    );
    if (invitedEmail == null || !mounted) return;
    AppSnackbar.success(context, LocaleKeys.mobile_teams_roster_success.tr(namedArgs: {'email': invitedEmail}));
  }

  /// El dirigente saca a un jugador de su equipo, después de confirmar (se deshace solo con una invitación o el código).
  Future<void> _takeOutOfTeam(PlayerModel member, TeamRoster roster) async {
    final name = playerDisplayName(member);
    final confirmed = await showConfirmationDialog(
      context,
      title: LocaleKeys.mobile_teams_roster_remove_title.tr(namedArgs: {'name': name}),
      content: _takeOutMessage(member, roster),
      confirmLabel: LocaleKeys.mobile_teams_roster_remove_confirm.tr(),
      cancelLabel: LocaleKeys.common_cancel.tr(),
    );
    if (!confirmed || !mounted) return;
    setState(() => _isChangingRoster = true);
    final problemKey = await _rosterActions.takeOut(teamId: roster.team.id, playerId: member.id);
    if (!mounted) return;
    setState(() => _isChangingRoster = false);
    if (problemKey != null) {
      AppSnackbar.error(context, problemKey.tr());
      return;
    }
    AppSnackbar.success(context, LocaleKeys.mobile_teams_roster_remove_success.tr(namedArgs: {'name': name}));
    await _reload();
  }

  /// Si es el capitán, el equipo se queda sin capitán hasta que el organizador designe otro, y lo debe saber quien lo saca.
  String _takeOutMessage(PlayerModel member, TeamRoster roster) {
    final message = LocaleKeys.mobile_teams_roster_remove_message.tr(namedArgs: {'team': roster.team.name});
    return member.isCaptain ? '$message\n\n${LocaleKeys.mobile_teams_roster_remove_captain_note.tr()}' : message;
  }

  /// Quien es capitán de ese equipo además pierde la capitanía al salir, y lo debe saber antes de confirmar.
  String _leaveMessage({required bool isCaptain}) {
    final message = LocaleKeys.mobile_teams_leave_message.tr();
    return isCaptain ? '$message\n\n${LocaleKeys.mobile_teams_leave_captain_note.tr()}' : message;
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
            child: FutureBuilder<PlayerTeams?>(
              future: _teamsData,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return _buildSkeleton();
                if (snapshot.hasError) return ErrorRetry(message: LocaleKeys.mobile_teams_load_error.tr(), onRetry: _reload);
                final data = snapshot.data;
                if (data == null) return _buildNoTeam();
                return _buildTeams(data);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        for (var block = 0; block < _skeletonBlocks; block++) ...[
          const SkeletonBox(height: _skeletonBlockHeight, radius: AppRadius.lg),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  /// Sin equipo: se puede entrar con el código que da su administrador, sin esperar una invitación.
  Widget _buildNoTeam() {
    return EmptyState(
      icon: Icons.groups_outlined,
      title: LocaleKeys.mobile_teams_empty_title.tr(),
      subtitle: LocaleKeys.mobile_teams_no_membership.tr(),
      onAdd: _joinWithCode,
      actionLabel: LocaleKeys.join_team_title.tr(),
      actionIcon: Icons.vpn_key_outlined,
    );
  }

  /// El selector de equipos (si hay varios), la tarjeta del elegido y, debajo, la sección que se mira.
  Widget _buildTeams(PlayerTeams data) {
    final roster = data.rosterOf(_activeTeam.activeTeamId);
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // Sin margen lateral: la fila de fichas llega de borde a borde y cada bloque pone el suyo.
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom),
        children: [
          if (data.rosters.length > 1) ..._buildTeamSelector(data, roster),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: Column(
              key: ValueKey('team-detail-${roster.team.id}'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TeamHeaderCard(roster: roster),
                const SizedBox(height: AppSpacing.md),
                ScopeSegmented<TeamSection>(
                  options: [for (final section in TeamSection.values) ScopeOption(value: section, label: section.translationKey.tr())],
                  selected: _section,
                  onChanged: _selectSection,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_section == TeamSection.squad) _buildSquad(data, roster) else _buildPerformance(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Con varios equipos, elegir uno cambia lo que ve toda la app: se dice aquí, donde se elige.
  List<Widget> _buildTeamSelector(PlayerTeams data, TeamRoster selected) {
    return [
      TeamSelectorRow(
        items: [
          for (final roster in data.rosters)
            TeamSelectorItem(teamId: roster.team.id, name: roster.team.name, logoUrl: roster.team.logoUrl, isCaptain: roster.isCaptain),
        ],
        selectedTeamId: selected.team.id,
        onSelected: _selectTeam,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
        child: Text(LocaleKeys.mobile_teams_active_hint.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
      ),
    ];
  }

  Widget _buildPerformance() {
    final performance = _performance;
    return performance == null ? const SizedBox.shrink() : TeamPerformanceView(notifier: performance);
  }

  /// La plantilla con el capitán primero y, al final, la acción de abandonar el equipo. Las capacidades pueden llegar después
  /// que la plantilla: por eso se reconstruye cuando cambian.
  Widget _buildSquad(PlayerTeams data, TeamRoster roster) {
    return ListenableBuilder(
      listenable: _capabilities,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _squadChildren(data, roster, isTeamManager: _capabilities.can(AccountCapability.manageTeamRoster)),
      ),
    );
  }

  List<Widget> _squadChildren(PlayerTeams data, TeamRoster roster, {required bool isTeamManager}) {
    final canChangeRoster = !_isLeaving && !_isChangingRoster;
    return [
      // Sigue en la plantilla pero la categoría no lo deja jugar: se le dice por qué y qué puede hacer.
      if (roster.cannotPlay) ...[
        CategoryEligibilityNotice(issue: roster.categoryIssue, onCompleteProfile: _completeProfile),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (isTeamManager) ...[
        _InviteButton(onPressed: canChangeRoster ? () => _inviteToTeam(roster) : null),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (roster.members.isEmpty)
        EmptyState(icon: Icons.person_search_outlined, title: LocaleKeys.mobile_teams_players_empty.tr(), subtitle: '')
      else
        for (final member in roster.members)
          TeamPlayerRow(
            player: member,
            isMe: member.id == data.player.id,
            onTakeOut: canChangeRoster && canTakeOutOfTeam(isTeamManager: isTeamManager, member: member, myPlayerId: data.player.id)
                ? () => _takeOutOfTeam(member, roster)
                : null,
          ),
      const SizedBox(height: AppSpacing.lg),
      _LeaveTeamButton(isBusy: _isLeaving, onPressed: () => _leaveTeam(data.player, roster)),
    ];
  }
}

/// «Invitar jugador»: la acción del dirigente sobre la plantilla. Suave, para no competir con lo que se mira.
class _InviteButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const _InviteButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.person_add_alt_1_outlined),
      label: Text(LocaleKeys.mobile_teams_roster_invite.tr()),
      style: AppButtonStyles.soft(context.palette).copyWith(minimumSize: const WidgetStatePropertyAll(Size.fromHeight(AppSizes.touchTarget))),
    );
  }
}

/// La acción de salir del equipo: discreta (texto sin borde) y en rojo, al final de la plantilla; se deshace solo con un
/// código o una invitación, por eso antes pide confirmación.
class _LeaveTeamButton extends StatelessWidget {
  final bool isBusy;
  final VoidCallback onPressed;

  const _LeaveTeamButton({required this.isBusy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: isBusy ? null : onPressed,
      icon: const Icon(Icons.logout),
      label: Text(LocaleKeys.mobile_teams_leave.tr()),
      style: TextButton.styleFrom(
        foregroundColor: context.palette.liveInk,
        minimumSize: const Size.fromHeight(AppSizes.touchTarget),
      ),
    );
  }
}
