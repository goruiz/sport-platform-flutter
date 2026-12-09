import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Un tramo de un día en el que ningún partido ocupa la cancha.
class AgendaFreeSlot {
  final DateTime startsAt;
  final DateTime endsAt;

  const AgendaFreeSlot({required this.startsAt, required this.endsAt});

  factory AgendaFreeSlot.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'tramo libre de cancha');
    return AgendaFreeSlot(startsAt: reader.requiredDateTime('startsAt'), endsAt: reader.requiredDateTime('endsAt'));
  }
}

/// Un tramo que ocupa un partido, desde su inicio hasta que termina (descanso incluido).
class AgendaBusySlot {
  final DateTime startsAt;
  final DateTime endsAt;
  final String matchId;

  /// Null cuando quien mira no ve ese equipo.
  final String? homeTeamName;
  final String? awayTeamName;
  final MatchStatus status;

  const AgendaBusySlot({
    required this.startsAt,
    required this.endsAt,
    required this.matchId,
    this.homeTeamName,
    this.awayTeamName,
    required this.status,
  });

  factory AgendaBusySlot.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'tramo ocupado de cancha');
    return AgendaBusySlot(
      startsAt: reader.requiredDateTime('startsAt'),
      endsAt: reader.requiredDateTime('endsAt'),
      matchId: reader.requiredString('matchId'),
      homeTeamName: reader.optionalString('homeTeamName'),
      awayTeamName: reader.optionalString('awayTeamName'),
      status: MatchStatus.fromApi(reader.optionalString('status')),
    );
  }
}

/// Lo que una cancha tiene libre un día (`GET /courts/{id}/availability`). Una cancha no tiene horario propio: el backend
/// lo calcula con el horario de toda la plataforma menos los partidos programados.
class CourtDayAvailability {
  final String courtId;
  final DateTime date;

  /// La hora de apertura y de cierre de las canchas de la plataforma, «HH:mm».
  final String opensAt;
  final String closesAt;
  final List<AgendaBusySlot> busySlots;
  final List<AgendaFreeSlot> freeSlots;

  const CourtDayAvailability({
    required this.courtId,
    required this.date,
    required this.opensAt,
    required this.closesAt,
    this.busySlots = const [],
    this.freeSlots = const [],
  });

  factory CourtDayAvailability.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'disponibilidad de cancha');
    return CourtDayAvailability(
      courtId: reader.requiredString('courtId'),
      date: reader.requiredDateTime('date'),
      opensAt: _hourAndMinute(reader.requiredString('opensAt')),
      closesAt: _hourAndMinute(reader.requiredString('closesAt')),
      busySlots: reader.list('busySlots', AgendaBusySlot.fromJson),
      freeSlots: reader.list('freeSlots', AgendaFreeSlot.fromJson),
    );
  }

  /// El backend manda la hora como «08:00:00»: se muestra «08:00».
  static String _hourAndMinute(String text) => text.length >= 5 ? text.substring(0, 5) : text;
}
