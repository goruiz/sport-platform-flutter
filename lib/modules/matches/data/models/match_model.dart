import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

class MatchModel {
  final String id;
  final String homeTeamId;
  final String awayTeamId;
  final DateTime matchDate;
  final String? location;
  final MatchStatus status;
  final int? homeScore;
  final int? awayScore;

  /// La tanda de penales que desempató un resultado igualado (de una eliminatoria, si la organización los permite); null
  /// si no la hubo. Los goles de la tanda no suman al marcador: `2 – 2` y penales `4 – 3` es un empate que ganó el local.
  final int? homePenaltyScore;
  final int? awayPenaltyScore;
  final String? courtId;

  /// El evento al que pertenece; null en un partido que se creó sin evento.
  final String? eventId;
  final DateTime createdAt;

  /// Cuándo termina el partido (hora + duración + descanso); a partir de ahí se puede registrar su
  /// resultado. Lo calcula el backend: es null si no lo envía.
  final DateTime? endsAt;

  /// Los nombres de lo que apuntan los ids, que el backend manda al leer partidos para no tener que bajar todos los
  /// equipos y eventos solo para rotularlos. Null si el jugador no ve ese equipo o evento.
  final String? homeTeamName;
  final String? awayTeamName;
  final String? eventName;

  /// Cuántas disputas contra el resultado siguen abiertas (las ve el panel del administrador); 0 si el backend no lo dice.
  final int openDisputeCount;

  /// Dónde cae en el campeonato (solo en un partido que generó el campeonato): la etapa (liga, grupo, eliminatoria…) y su número de
  /// jornada o ronda, grupo y partido de un cruce de ida y vuelta. Todos null en uno creado a mano.
  final String? stage;
  final int? roundNumber;
  final int? groupNumber;
  final int? legNumber;

  const MatchModel({
    required this.id,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.matchDate,
    this.location,
    required this.status,
    this.homeScore,
    this.awayScore,
    this.homePenaltyScore,
    this.awayPenaltyScore,
    this.courtId,
    this.eventId,
    required this.createdAt,
    this.endsAt,
    this.homeTeamName,
    this.awayTeamName,
    this.eventName,
    this.openDisputeCount = 0,
    this.stage,
    this.roundNumber,
    this.groupNumber,
    this.legNumber,
  });

  bool get hasScore => homeScore != null && awayScore != null;

  /// El partido se definió en una tanda de penales (el backend guarda los dos valores juntos o ninguno).
  bool get hasPenaltyShootout => hasScore && homePenaltyScore != null && awayPenaltyScore != null;

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'partido');
    return MatchModel(
      id: reader.requiredString('id'),
      homeTeamId: reader.requiredString('homeTeamId'),
      awayTeamId: reader.requiredString('awayTeamId'),
      matchDate: reader.requiredDateTime('matchDate'),
      location: reader.optionalString('location'),
      status: MatchStatus.fromApi(reader.optionalString('status')),
      homeScore: reader.optionalInt('homeScore'),
      awayScore: reader.optionalInt('awayScore'),
      homePenaltyScore: reader.optionalInt('homePenaltyScore'),
      awayPenaltyScore: reader.optionalInt('awayPenaltyScore'),
      courtId: reader.optionalString('courtId'),
      eventId: reader.optionalString('eventId'),
      createdAt: reader.requiredDateTime('createdAt'),
      endsAt: reader.optionalDateTime('endsAt'),
      homeTeamName: reader.optionalString('homeTeamName'),
      awayTeamName: reader.optionalString('awayTeamName'),
      eventName: reader.optionalString('eventName'),
      openDisputeCount: reader.optionalInt('openDisputeCount') ?? 0,
      stage: reader.optionalString('stage'),
      roundNumber: reader.optionalInt('roundNumber'),
      groupNumber: reader.optionalInt('groupNumber'),
      legNumber: reader.optionalInt('legNumber'),
    );
  }

  MatchModel copyWith({
    String? id,
    String? homeTeamId,
    String? awayTeamId,
    DateTime? matchDate,
    String? location,
    MatchStatus? status,
    int? homeScore,
    int? awayScore,
    int? homePenaltyScore,
    int? awayPenaltyScore,
    String? courtId,
    String? eventId,
    DateTime? createdAt,
    DateTime? endsAt,
    String? homeTeamName,
    String? awayTeamName,
    String? eventName,
    int? openDisputeCount,
    String? stage,
    int? roundNumber,
    int? groupNumber,
    int? legNumber,
  }) =>
      MatchModel(
        id: id ?? this.id,
        homeTeamId: homeTeamId ?? this.homeTeamId,
        awayTeamId: awayTeamId ?? this.awayTeamId,
        matchDate: matchDate ?? this.matchDate,
        location: location ?? this.location,
        status: status ?? this.status,
        homeScore: homeScore ?? this.homeScore,
        awayScore: awayScore ?? this.awayScore,
        homePenaltyScore: homePenaltyScore ?? this.homePenaltyScore,
        awayPenaltyScore: awayPenaltyScore ?? this.awayPenaltyScore,
        courtId: courtId ?? this.courtId,
        eventId: eventId ?? this.eventId,
        createdAt: createdAt ?? this.createdAt,
        endsAt: endsAt ?? this.endsAt,
        homeTeamName: homeTeamName ?? this.homeTeamName,
        awayTeamName: awayTeamName ?? this.awayTeamName,
        eventName: eventName ?? this.eventName,
        openDisputeCount: openDisputeCount ?? this.openDisputeCount,
        stage: stage ?? this.stage,
        roundNumber: roundNumber ?? this.roundNumber,
        groupNumber: groupNumber ?? this.groupNumber,
        legNumber: legNumber ?? this.legNumber,
      );
}
