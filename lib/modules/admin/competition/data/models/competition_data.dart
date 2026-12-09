import 'package:sport_platform/modules/admin/competition/data/models/competition_event.dart';
import 'package:sport_platform/modules/admin/competition/data/models/team_registration.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Lo que leen juntas las pantallas de solo lectura: los eventos y, cuando la pantalla cuenta lo que hizo cada uno, sus
/// equipos, inscripciones y partidos.
class CompetitionData {
  final List<CompetitionEvent> events;

  /// Vacío en una pantalla que solo necesita los eventos (Rankings).
  final List<TeamModel> teams;
  final List<TeamRegistration> registrations;
  final List<MatchModel> matches;

  /// El nombre de cada organización por su id. Solo el propietario puede leerlos: para un administrador, o si la lectura
  /// falla, queda vacío.
  final Map<String, String> organizationNames;

  const CompetitionData({
    required this.events,
    this.teams = const [],
    this.registrations = const [],
    this.matches = const [],
    this.organizationNames = const {},
  });
}
