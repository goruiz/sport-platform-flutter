import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/shared/domain/pagination.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/datasource/court_agenda_service.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/court_availability_models.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_limits.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/court_agenda_rules.dart';
import 'package:sport_platform/modules/matches/data/datasource/matches_service.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/summary_status.dart';

/// La agenda de una cancha: qué tiene libre y ocupado el día que se elige y los partidos que le quedan programados desde que
/// se abrió. Cada bloque se lee por su cuenta (uno puede fallar sin tapar al otro) y la respuesta de un día que ya se dejó
/// nunca pisa la del nuevo.
class CourtAgendaNotifier extends ChangeNotifier {
  final String courtId;
  final CourtAgendaService _agendaService;
  final MatchesService _matchesService;

  CourtAgendaNotifier({required this.courtId, CourtAgendaService? agendaService, MatchesService? matchesService, DateTime Function()? clock})
      : _agendaService = agendaService ?? CourtAgendaService(),
        _matchesService = matchesService ?? MatchesService(),
        openedAt = (clock ?? DateTime.now)() {
    _selectedDay = dateOnly(openedAt);
  }

  /// El momento en que se abrió la cancha: «hoy» y «desde ahora» se cuentan desde él, así los dos bloques concuerdan.
  final DateTime openedAt;

  late DateTime _selectedDay;
  SummaryStatus _availabilityStatus = SummaryStatus.loading;
  CourtDayAvailability? _availability;
  SummaryStatus _matchesStatus = SummaryStatus.loading;
  List<MatchModel> _matches = const [];
  int _matchesPageIndex = 0;

  /// Cuenta las lecturas de cada bloque: la respuesta de una que ya no es la última se descarta.
  int _availabilityRequest = 0;
  bool _isDisposed = false;

  DateTime get selectedDay => _selectedDay;
  bool get isToday => _selectedDay == dateOnly(openedAt);
  SummaryStatus get availabilityStatus => _availabilityStatus;
  CourtDayAvailability? get availability => _availability;
  SummaryStatus get matchesStatus => _matchesStatus;

  /// Los partidos programados, el más próximo primero.
  List<MatchModel> get matches => _matches;
  int get matchesPageIndex => clampPageIndex(_matchesPageIndex, _matches.length, ComplexLimits.agendaMatchesPageSize);
  List<MatchModel> get matchesOfPage => paginateItems(_matches, pageIndex: matchesPageIndex, pageSize: ComplexLimits.agendaMatchesPageSize);

  Future<void> load() => Future.wait([loadAvailability(), loadMatches()]);

  Future<void> loadAvailability() async {
    final request = ++_availabilityRequest;
    _availabilityStatus = SummaryStatus.loading;
    _notify();
    CourtDayAvailability? availability;
    var status = SummaryStatus.ready;
    try {
      availability = await _agendaService.getAvailability(courtId, _selectedDay);
    } catch (error, stackTrace) {
      AppLogger.error('CourtAgendaNotifier.loadAvailability', error, stackTrace);
      status = SummaryStatus.failed;
    }
    if (request != _availabilityRequest) return;
    _availability = availability;
    _availabilityStatus = status;
    _notify();
  }

  Future<void> loadMatches() async {
    _matchesStatus = SummaryStatus.loading;
    _notify();
    var status = SummaryStatus.ready;
    var matches = const <MatchModel>[];
    try {
      matches = sortByStart(await _matchesService.getByCourt(courtId, from: openedAt), (match) => match.matchDate);
    } catch (error, stackTrace) {
      AppLogger.error('CourtAgendaNotifier.loadMatches', error, stackTrace);
      status = SummaryStatus.failed;
    }
    _matches = matches;
    _matchesStatus = status;
    _matchesPageIndex = 0;
    _notify();
  }

  Future<void> selectDay(DateTime day) {
    final selected = dateOnly(day);
    if (selected == _selectedDay) return Future.value();
    _selectedDay = selected;
    return loadAvailability();
  }

  Future<void> goToPreviousDay() => selectDay(addDaysToDate(_selectedDay, -1));

  Future<void> goToNextDay() => selectDay(addDaysToDate(_selectedDay, 1));

  Future<void> goToToday() => selectDay(openedAt);

  void goToMatchesPage(int pageIndex) {
    _matchesPageIndex = pageIndex;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
