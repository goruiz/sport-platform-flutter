import 'package:sport_platform/modules/admin/events/data/models/event_registration.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';

/// Los equipos inscritos y los partidos de todos los eventos, tal como se leen de una vez para contar el avance de cada
/// uno. Un evento sin ninguno no aparece en los mapas: la falta de una clave significa «cero», no «no se sabe».
class EventActivity {
  final Map<String, List<EventRegistration>> registrationsByEventId;
  final Map<String, List<MatchModel>> matchesByEventId;

  const EventActivity({required this.registrationsByEventId, required this.matchesByEventId});
}
