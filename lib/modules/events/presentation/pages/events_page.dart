import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/constants/app_constants.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/pages/league_detail_page.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/data/providers/events_explorer_notifier.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';
import 'package:sport_platform/modules/events/shared/presentation/widgets/event_card.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/modules/teams/presentation/widgets/active_team_pill.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/filter_chips.dart';
import 'package:sport_platform/shared/widgets/header_icon_button.dart';
import 'package:sport_platform/shared/widgets/scope_segmented.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// Explorar los eventos: por defecto los del equipo activo del jugador (el que eligió en «Equipo»; con varios equipos se
/// cambia desde aquí) o, a elección, todos los que ve (los de su organización y los públicos). Se busca por texto, se filtra
/// por estado y se descargan de a poco, porque la lista puede crecer con todos los eventos públicos de la plataforma.
class EventsPage extends StatefulWidget {
  final MenuItemModel item;

  const EventsPage({super.key, required this.item});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  /// Los estados que se ofrecen para filtrar; «cancelado» no sirve para explorar.
  static const _filterableStatuses = [EventStatus.active, EventStatus.upcoming, EventStatus.finished];

  /// A cuántos píxeles del final de la lista se pide la página que sigue.
  static const _loadMoreThreshold = 300.0;

  static const int _skeletonCards = 4;
  static const double _skeletonCardHeight = 96;

  late final EventsExplorerNotifier _explorer;
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;
  bool _isSearchOpen = false;

  @override
  void initState() {
    super.initState();
    _explorer = EventsExplorerNotifier(
      searchService: getIt(),
      teamEventsService: getIt(),
      playersService: getIt(),
      activeTeam: getIt(),
    );
    _scrollController.addListener(_loadMoreNearTheEnd);
    _explorer.load();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    _explorer.dispose();
    super.dispose();
  }

  void _loadMoreNearTheEnd() {
    final position = _scrollController.position;
    if (position.extentAfter < _loadMoreThreshold) _explorer.loadMore();
  }

  /// Se busca cuando la persona deja de teclear, no con cada letra: una sola petición por «copa quito».
  void _onSearchChanged(String text) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(AppConstants.searchDebounce.value, () => _explorer.search(text));
  }

  /// Cerrar la búsqueda la borra: no se deja un filtro puesto que ya no se ve.
  void _toggleSearch() {
    setState(() => _isSearchOpen = !_isSearchOpen);
    if (_isSearchOpen || _searchController.text.isEmpty) return;
    _searchController.clear();
    _onSearchChanged('');
  }

  void _openEvent(EventModel event) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LeagueDetailPage(event: event),
      ),
    );
  }

  String _statusLabel(EventStatus status) => switch (status) {
        EventStatus.active => LocaleKeys.mobile_events_status_active.tr(),
        EventStatus.upcoming => LocaleKeys.mobile_events_status_upcoming.tr(),
        EventStatus.finished => LocaleKeys.mobile_events_status_finished.tr(),
        EventStatus.cancelled => LocaleKeys.mobile_events_status_cancelled.tr(),
      };

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: ListenableBuilder(
        listenable: _explorer,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              title: widget.item.localizedName,
              trailing: HeaderIconButton(
                icon: Icons.search,
                semanticLabel: LocaleKeys.mobile_events_search_label.tr(),
                isActive: _isSearchOpen,
                onTap: _toggleSearch,
              ),
            ),
            _buildScopeSelector(),
            if (_isSearchOpen) _buildSearchField(),
            _buildStatusChips(),
            const SizedBox(height: AppSpacing.sm),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  /// Quien tiene equipo elige entre los eventos de su equipo y todos; en «Mi equipo» se dice de cuál equipo son (con varios
  /// equipos) y se puede cambiar desde aquí.
  Widget _buildScopeSelector() {
    if (!_explorer.hasTeam) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScopeSegmented<EventsScope>(
            options: [
              ScopeOption(value: EventsScope.myTeam, label: LocaleKeys.mobile_events_scope_mine.tr()),
              ScopeOption(value: EventsScope.all, label: LocaleKeys.mobile_events_scope_all.tr()),
            ],
            selected: _explorer.scope,
            onChanged: _explorer.selectScope,
          ),
          if (_explorer.scope == EventsScope.myTeam) const ActiveTeamPill(margin: EdgeInsets.only(top: AppSpacing.sm)),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
      child: AppSearchField(
        controller: _searchController,
        hint: LocaleKeys.mobile_events_search_hint.tr(),
        onChanged: _onSearchChanged,
      ),
    );
  }

  /// Sin cuentas: la lista se descarga de a poco y el total de cada estado no se conoce hasta tenerla entera.
  Widget _buildStatusChips() {
    return FilterChips<EventStatus?>(
      items: [
        FilterChipItem(value: null, label: LocaleKeys.mobile_events_all.tr()),
        for (final status in _filterableStatuses) FilterChipItem(value: status, label: _statusLabel(status)),
      ],
      selected: _explorer.status,
      onSelected: _explorer.selectStatus,
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        for (var card = 0; card < _skeletonCards; card++) ...[
          const SkeletonBox(height: _skeletonCardHeight, radius: AppRadius.row),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildResults() {
    if (_explorer.loading && _explorer.events.isEmpty) {
      return _buildSkeleton();
    }
    if (_explorer.error != null && _explorer.events.isEmpty) {
      return ErrorRetry(message: _explorer.error!.tr(), onRetry: _explorer.load);
    }
    if (_explorer.events.isEmpty) return _buildEmpty();

    return RefreshIndicator(
      onRefresh: _explorer.load,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom),
        itemCount: _explorer.events.length + 1,
        itemBuilder: (context, index) {
          if (index == _explorer.events.length) return _buildListFooter();
          final event = _explorer.events[index];
          return EventCard(
            event: event,
            typeIcon: Icons.emoji_events_outlined,
            onTap: () => _openEvent(event),
          );
        },
      ),
    );
  }

  /// Al final de la lista: el cargando de la página que sigue, o cuántos eventos hay si ya están todos.
  Widget _buildListFooter() {
    if (_explorer.loadingMore) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator(color: context.palette.action, strokeWidth: 2.5)),
      );
    }
    if (_explorer.hasMore) {
      return TextButton(
        onPressed: _explorer.loadMore,
        child: Text(LocaleKeys.mobile_events_load_more.tr()),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: Text(
          LocaleKeys.mobile_events_results_count.tr(namedArgs: {'count': '${_explorer.totalElements}'}),
          style: AppTextStyles.footnote.copyWith(color: context.palette.ink3),
        ),
      ),
    );
  }

  /// Sin eventos que mostrar: «sin resultados» si hay una búsqueda o un estado puestos; si no, que el equipo aún no juega
  /// ninguno (con el atajo a todos los eventos) o que no hay eventos.
  Widget _buildEmpty() {
    final isFiltering = _explorer.isFiltering;
    final isTeamWithoutEvents = !isFiltering && _explorer.scope == EventsScope.myTeam;
    final String titleKey;
    final String subtitleKey;
    if (isFiltering) {
      titleKey = LocaleKeys.mobile_events_no_results_title;
      subtitleKey = LocaleKeys.mobile_events_no_results_subtitle;
    } else if (isTeamWithoutEvents) {
      titleKey = LocaleKeys.mobile_events_empty_mine_title;
      subtitleKey = LocaleKeys.mobile_events_empty_mine_subtitle;
    } else {
      titleKey = LocaleKeys.mobile_events_empty_title;
      subtitleKey = LocaleKeys.mobile_events_empty_subtitle;
    }
    return RefreshIndicator(
      onRefresh: _explorer.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // Alto mínimo y no fijo: con el botón «Ver todos los eventos» el contenido puede ser más alto que la mitad de la
          // pantalla y entonces debe crecer (la lista se desplaza) en vez de desbordarse.
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height * 0.5),
            child: EmptyState(
              icon: isFiltering ? Icons.filter_list_off : Icons.emoji_events_outlined,
              title: titleKey.tr(),
              subtitle: subtitleKey.tr(),
              onAdd: isTeamWithoutEvents ? () => _explorer.selectScope(EventsScope.all) : null,
              actionLabel: LocaleKeys.mobile_events_see_all.tr(),
              actionIcon: Icons.public,
            ),
          ),
        ],
      ),
    );
  }
}
