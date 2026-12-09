import 'package:flutter/foundation.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_event.dart';
import 'package:sport_platform/modules/admin/competition/domain/competition_activity.dart';
import 'package:sport_platform/modules/admin/competition/domain/match_lines.dart';
import 'package:sport_platform/modules/admin/competition/domain/match_progress.dart';
import 'package:sport_platform/modules/admin/competition/presentation/providers/competition_store.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';

/// Los filtros de la pantalla Partidos (búsqueda, evento y avance) y la página de cada sección de administrador.
class MatchesNotifier extends ChangeNotifier {
  /// Cuántos partidos se enseñan por página en el teléfono.
  static const int pageSize = 10;

  final CompetitionStore store;

  MatchesNotifier(this.store) {
    store.addListener(notifyListeners);
  }

  String _search = '';
  String? _eventId;
  MatchProgress? _progress;
  final Map<String?, int> _pageByOrganization = {};
  String? _unknownTeamLabel;

  String get search => _search;
  String? get eventId => _eventId;
  MatchProgress? get progress => _progress;
  bool get hasFilters => _search.trim().isNotEmpty || _eventId != null || _progress != null;

  /// Hay que decirle cómo se llama «equipo desconocido» en el idioma activo: la pantalla lo pasa en cada construcción.
  void useUnknownTeamLabel(String label) => _unknownTeamLabel = label;

  List<MatchLine> get _allLines =>
      buildMatchLines(data: store.data, now: store.loadedAt, unknownTeamLabel: _unknownTeamLabel ?? '');

  bool get hasAnyMatch => store.data.matches.isNotEmpty;

  /// Los eventos que se pueden elegir como filtro, los más relevantes primero.
  List<CompetitionEvent> get eventOptions => [...store.data.events]..sort(compareEventsByRelevance);

  /// Cuántos partidos hay de cada avance con la búsqueda y el evento elegidos (el avance elegido no cuenta: son las fichas).
  Map<MatchProgress, int> get counts => countByProgress(filterMatchLines(_allLines, search: _search, eventId: _eventId));

  int get totalWithoutProgressFilter => counts.values.fold(0, (sum, count) => sum + count);

  /// Los partidos que dejan los filtros, ordenados y separados por administrador.
  List<OrganizationGroup<MatchLine>> get groups {
    final lines = sortMatchLines(filterMatchLines(_allLines, search: _search, eventId: _eventId, progress: _progress));
    return store.groupItems(lines, (line) => line.organizationId);
  }

  int pageIndexOf(OrganizationGroup<MatchLine> group, int totalRows) {
    final last = totalRows <= 0 ? 0 : (totalRows - 1) ~/ pageSize;
    return (_pageByOrganization[group.organizationId] ?? 0).clamp(0, last);
  }

  void goToPage(OrganizationGroup<MatchLine> group, int pageIndex) {
    _pageByOrganization[group.organizationId] = pageIndex;
    notifyListeners();
  }

  void setSearch(String value) => _changeFilters(() => _search = value);
  void setEvent(String? value) => _changeFilters(() => _eventId = value);
  void setProgress(MatchProgress? value) => _changeFilters(() => _progress = value);

  void clearFilters() => _changeFilters(() {
        _search = '';
        _eventId = null;
        _progress = null;
      });

  /// Cambiar un filtro vuelve a la primera página de todas las secciones.
  void _changeFilters(VoidCallback change) {
    change();
    _pageByOrganization.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    store.removeListener(notifyListeners);
    super.dispose();
  }
}
