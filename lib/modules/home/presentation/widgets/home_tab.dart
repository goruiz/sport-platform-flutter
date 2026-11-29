import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/modules/module_urls.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/enums/league_detail_tab.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/pages/league_detail_page.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/event_progress.dart';
import 'package:sport_platform/modules/home/data/datasource/home_dashboard_service.dart';
import 'package:sport_platform/modules/home/domain/home_shortcuts.dart';
import 'package:sport_platform/modules/home/presentation/widgets/children_sheet.dart';
import 'package:sport_platform/modules/home/presentation/widgets/email_verification_banner.dart';
import 'package:sport_platform/modules/home/presentation/widgets/event_in_progress_card.dart';
import 'package:sport_platform/modules/home/presentation/widgets/home_header.dart';
import 'package:sport_platform/modules/home/presentation/widgets/invitations_card.dart';
import 'package:sport_platform/modules/home/presentation/widgets/join_team_card.dart';
import 'package:sport_platform/modules/home/presentation/widgets/next_match_ticket.dart';
import 'package:sport_platform/modules/home/presentation/widgets/shortcut_tiles.dart';
import 'package:sport_platform/modules/home/presentation/widgets/team_standing_card.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/presentation/pages/match_detail_page.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_row.dart';
import 'package:sport_platform/modules/players/presentation/pages/invitations_page.dart';
import 'package:sport_platform/modules/players/presentation/pages/join_team_page.dart';
import 'package:sport_platform/modules/players/presentation/providers/invitations_notifier.dart';
import 'package:sport_platform/modules/reports/domain/team_report.dart';
import 'package:sport_platform/modules/teams/data/providers/active_team_notifier.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/brand_header.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/section_header.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

/// La pantalla de inicio: la cabecera verde con el saludo, la entrada del próximo partido con «¿Vas al partido?», cómo va el
/// equipo en la liga, su último resultado, los atajos y el torneo en curso. Quien aún no tiene equipo ve, en lugar de lo del
/// equipo, cómo unirse a uno.
class HomeTab extends StatefulWidget {
  /// Las pantallas del menú del backend que no están en la barra inferior.
  final List<MenuItemModel> menuItems;
  final bool isLoadingMenu;
  final bool menuError;
  final VoidCallback onRetryMenu;
  final ValueChanged<String>? onNavigate;

  const HomeTab({
    super.key,
    required this.menuItems,
    required this.isLoadingMenu,
    required this.menuError,
    required this.onRetryMenu,
    this.onNavigate,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  static const int _recentFormLength = 5;
  static const double _ticketSkeletonHeight = 190;

  final _dashboardService = HomeDashboardService();
  final _activeTeam = getIt<ActiveTeamNotifier>();
  late Future<HomeDashboardData> _dashboardFuture;

  /// El equipo activo cuya lectura está en curso o terminó por última vez: lo que se compara para saber si cambió. Null
  /// mientras llega la primera lectura o si no tiene equipo.
  String? _watchedTeamId;

  @override
  void initState() {
    super.initState();
    _activeTeam.addListener(_onActiveTeamChanged);
    _dashboardFuture = _loadDashboard();
  }

  @override
  void dispose() {
    _activeTeam.removeListener(_onActiveTeamChanged);
    super.dispose();
  }

  Future<HomeDashboardData> _loadDashboard() async {
    final data = await _dashboardService.load();
    _watchedTeamId = data.activeTeamId;
    return data;
  }

  /// El jugador eligió ver otro de sus equipos (desde la pantalla «Equipo» o desde el chip de aquí): el inicio se vuelve a
  /// leer con los partidos de ese equipo. Los avisos que no cambian el equipo activo no recargan nada.
  void _onActiveTeamChanged() {
    final activeTeamId = _activeTeam.activeTeamId;
    final watchedTeamId = _watchedTeamId;
    if (watchedTeamId == null || activeTeamId == watchedTeamId || !mounted) return;
    _watchedTeamId = activeTeamId;
    _refreshDashboard();
  }

  Future<void> _joinWithCode() async {
    final joined = await JoinTeamPage.open(context);
    if (joined && mounted) await _refreshDashboard();
  }

  Future<void> _refreshDashboard() async {
    // Con llaves y no con flecha: una flecha devuelve el Future y, en modo debug, `setState` lo rechaza antes de
    // reconstruir, así que el inicio se quedaba con los datos del equipo anterior.
    setState(() {
      _dashboardFuture = _loadDashboard();
    });
    await _dashboardFuture;
  }

  void _openMatch(MatchModel match, HomeDashboardData data) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MatchDetailPage(
          match: match,
          homeName: data.teamName(match.homeTeamId),
          awayName: data.teamName(match.awayTeamId),
          eventName: data.eventName(match.eventId),
        ),
      ),
    );
  }

  void _openStandings(EventModel event) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LeagueDetailPage(event: event, initialTab: LeagueDetailTab.standings)),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return RefreshIndicator(
      onRefresh: _refreshDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HomeHeader(),
            // Lo que va debajo de la cabecera sube sobre ella: la entrada del próximo partido la solapa.
            HeroOverlap(
              overlap: BrandHeaderVariant.home.overlap,
              child: FutureBuilder<HomeDashboardData>(
                future: _dashboardFuture,
                builder: (context, snapshot) => _buildBody(snapshot),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AsyncSnapshot<HomeDashboardData> snapshot) {
    final data = snapshot.data;
    final isLoading = snapshot.connectionState == ConnectionState.waiting;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _padded(_buildHero(snapshot)),
        const InvitationsCard(),
        const Padding(padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 0), child: EmailVerificationBanner()),
        if (data != null) ..._buildSummarySections(data),
        if (!isLoading) _buildShortcutsSection(canJoinWithCode: data != null && data.currentTeam == null),
        if (data != null) _buildEventSection(data),
        if (isLoading) _padded(const SkeletonBox(height: AppSizes.touchTarget + AppSpacing.xxl), top: AppSpacing.section),
      ],
    );
  }

  Widget _padded(Widget child, {double top = 0}) => Padding(padding: EdgeInsets.fromLTRB(AppSpacing.page, top, AppSpacing.page, 0), child: child);

  /// Un bloque con su título y, si lo hay, un enlace a su pantalla.
  Widget _section({required String title, required Widget child, String? linkLabel, VoidCallback? onLinkTap}) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.section, AppSpacing.page, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: SectionHeader(title: title, trailing: linkLabel, onTrailingTap: onLinkTap),
            ),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      );

  // ---------------------------------------------------------------- entrada del próximo partido

  /// Lo primero de la pantalla, sobre la cabecera: la entrada del próximo partido o, si no hay, por qué y qué hacer.
  Widget _buildHero(AsyncSnapshot<HomeDashboardData> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) return const SkeletonBox(height: _ticketSkeletonHeight, radius: AppRadius.ticket);
    if (snapshot.hasError) return _buildLoadError();
    final data = snapshot.data!;
    if (data.currentTeam == null) return JoinTeamCard(onJoin: _joinWithCode);
    final match = data.nextMatch();
    if (match == null) return _buildNoNextMatch();
    return NextMatchTicket(
      match: match,
      homeName: data.teamName(match.homeTeamId),
      awayName: data.teamName(match.awayTeamId),
      eventName: data.eventName(match.eventId),
      onOpen: () => _openMatch(match, data),
    );
  }

  Widget _buildNoNextMatch() {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.ticket),
        border: Border.all(color: palette.line),
        boxShadow: palette.shadowLarge,
      ),
      child: EmptyState(
        icon: Icons.sports_soccer,
        title: LocaleKeys.home_no_match_title.tr(),
        subtitle: LocaleKeys.home_no_match_subtitle.tr(),
        actionLabel: LocaleKeys.home_no_match_action.tr(),
        actionIcon: Icons.emoji_events_outlined,
        onAdd: () => widget.onNavigate?.call(ModuleUrls.events),
      ),
    );
  }

  Widget _buildLoadError() {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cloud_off_outlined, color: palette.ink3, size: 26),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(LocaleKeys.mobile_home_load_error.tr(), style: AppTextStyles.cardTitle.copyWith(color: palette.ink))),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: _refreshDashboard,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(LocaleKeys.common_retry.tr()),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- resúmenes del equipo

  /// «Tu equipo en la liga» y «Último resultado»: cada bloque solo aparece si tiene algo que contar.
  List<Widget> _buildSummarySections(HomeDashboardData data) {
    final team = data.currentTeam;
    final standing = data.standing;
    final standingEvent = data.standingEvent;
    final latestResult = data.latestResult();
    return [
      if (team != null && standing != null && standingEvent != null)
        _section(
          title: LocaleKeys.home_standing_title.tr(),
          child: TeamStandingCard(
            teamName: team.name,
            standing: standing,
            recentForm: buildRecentForm(team.id, data.matches, limit: _recentFormLength),
            onOpenTable: () => _openStandings(standingEvent),
          ),
        ),
      if (latestResult != null)
        _section(
          title: LocaleKeys.home_section_latest_result.tr(),
          linkLabel: LocaleKeys.home_view_matches.tr(),
          onLinkTap: () => widget.onNavigate?.call(ModuleUrls.matches),
          child: MatchRow(
            match: latestResult,
            homeName: data.teamName(latestResult.homeTeamId),
            awayName: data.teamName(latestResult.awayTeamId),
            myTeamId: data.activeTeamId,
            onTap: () => _openMatch(latestResult, data),
          ),
        ),
    ];
  }

  // ---------------------------------------------------------------- atajos

  Widget _buildShortcutsSection({required bool canJoinWithCode}) {
    return _section(
      title: LocaleKeys.home_shortcuts_title.tr(),
      child: _buildShortcuts(canJoinWithCode: canJoinWithCode),
    );
  }

  Widget _buildShortcuts({required bool canJoinWithCode}) {
    if (widget.isLoadingMenu) return const SkeletonBox(height: AppSizes.touchTarget + AppSpacing.xxl);
    if (widget.menuError) return _buildMenuError();
    final layout = layoutHomeShortcuts(buildHomeShortcuts(widget.menuItems, canJoinWithCode: canJoinWithCode));
    final notifier = getIt<InvitationsNotifier>();
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        final views = [for (final shortcut in layout.all) _viewOf(shortcut, pendingInvitations: notifier.pendingCount)];
        final tiles = [for (final shortcut in layout.tiles) _viewOf(shortcut, pendingInvitations: notifier.pendingCount)];
        if (layout.hasMore) {
          tiles.add(
            HomeShortcutView(
              label: LocaleKeys.home_shortcuts_more.tr(),
              icon: Icons.more_horiz,
              onTap: () => ChildrenSheet.show(context, title: LocaleKeys.home_shortcuts_title.tr(), shortcuts: views),
            ),
          );
        }
        // Un solo tono por fila: los cuadritos reparten el ancho, y los que faltan para completarla dejan su hueco.
        return ShortcutTiles(tiles: tiles);
      },
    );
  }

  HomeShortcutView _viewOf(HomeShortcut shortcut, {required int pendingInvitations}) {
    switch (shortcut.kind) {
      case HomeShortcutKind.menuItem:
        final item = shortcut.item!;
        return HomeShortcutView(
          label: item.localizedName,
          icon: MenuItemModel.iconOutlinedFromString(item.icon),
          description: item.localizedDescription,
          onTap: () => widget.onNavigate?.call(item.url!),
        );
      case HomeShortcutKind.invitations:
        return HomeShortcutView(
          label: LocaleKeys.invitations_title.tr(),
          icon: Icons.mail_outline,
          badgeCount: pendingInvitations,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InvitationsPage())),
        );
      case HomeShortcutKind.joinWithCode:
        return HomeShortcutView(label: LocaleKeys.home_shortcuts_join_with_code.tr(), icon: Icons.vpn_key_outlined, onTap: _joinWithCode);
    }
  }

  Widget _buildMenuError() {
    final palette = context.palette;
    return AppCard(
      onTap: widget.onRetryMenu,
      child: Row(
        children: [
          Icon(Icons.refresh, color: palette.actionInk, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(LocaleKeys.home_menu_error.tr(), style: AppTextStyles.body.copyWith(color: palette.ink2))),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- torneo

  /// El torneo del jugador: «En curso» si ya empezó; si no, «Próximo evento». Sin ninguno, invita a explorar.
  Widget _buildEventSection(HomeDashboardData data) {
    final event = data.nextEvent();
    final palette = context.palette;
    if (event == null) {
      return _section(
        title: LocaleKeys.home_section_next_event.tr(),
        child: AppCard(
          onTap: () => widget.onNavigate?.call(ModuleUrls.events),
          child: Row(
            children: [
              Icon(Icons.event_outlined, color: palette.ink3, size: 28),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(LocaleKeys.home_no_next_event.tr(), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                    Text(LocaleKeys.home_no_next_event_subtitle.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    final isInProgress = isEventInProgress(event, DateTime.now());
    return _section(
      title: isInProgress ? LocaleKeys.home_in_progress_title.tr() : LocaleKeys.home_section_next_event.tr(),
      child: EventInProgressCard(event: event, onTap: () => widget.onNavigate?.call(ModuleUrls.events)),
    );
  }
}
