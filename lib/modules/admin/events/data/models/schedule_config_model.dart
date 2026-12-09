import 'package:sport_platform/core/network/json_reader.dart';

/// Cómo se arma el calendario de un evento (`GET /events/{id}/schedule-config`).
class ScheduleConfigModel {
  final String id;
  final String eventId;

  /// Los días como los guarda el backend (`MONDAY`…); `parsePlayDays` se queda con los que la app conoce.
  final List<String> playDays;

  /// `HH:mm`, o `HH:mm:ss` si trae segundos.
  final String startTime;
  final int matchDurationMinutes;
  final int breakBetweenHalvesMinutes;
  final int breakBetweenMatchesMinutes;
  final String? courtId;

  /// Los días (`yyyy-MM-dd`) en que este evento no juega, además de los feriados registrados.
  final List<String> blockedDates;

  const ScheduleConfigModel({
    required this.id,
    required this.eventId,
    required this.playDays,
    required this.startTime,
    required this.matchDurationMinutes,
    required this.breakBetweenHalvesMinutes,
    required this.breakBetweenMatchesMinutes,
    this.courtId,
    this.blockedDates = const [],
  });

  factory ScheduleConfigModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'calendario');
    return ScheduleConfigModel(
      id: reader.requiredString('id'),
      eventId: reader.requiredString('eventId'),
      playDays: _stringsOf(json['playDays']),
      startTime: reader.requiredString('startTime'),
      matchDurationMinutes: reader.requiredInt('matchDurationMinutes'),
      // El descanso entre tiempos no lo usa el generador todavía: un backend que no lo manda cuenta como 0.
      breakBetweenHalvesMinutes: reader.optionalInt('breakBetweenHalvesMinutes') ?? 0,
      breakBetweenMatchesMinutes: reader.optionalInt('breakBetweenMatchesMinutes') ?? 0,
      courtId: reader.optionalString('courtId'),
      blockedDates: _stringsOf(json['blockedDates']),
    );
  }
}

List<String> _stringsOf(dynamic value) => [for (final item in value as List<dynamic>? ?? const []) item.toString()];

/// Lo que dejó la generación del calendario. Los partidos pendientes anteriores se reemplazan, así que quien lista
/// partidos los vuelve a leer: de la respuesta solo interesa cuántos son y de qué día a qué día.
class GenerateScheduleResult {
  final int matchCount;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const GenerateScheduleResult({required this.matchCount, this.firstDate, this.lastDate});

  factory GenerateScheduleResult.fromJson(Map<String, dynamic> json) {
    final matches = json['matches'] as List<dynamic>? ?? const [];
    final dates = [
      for (final match in matches)
        if (match is Map<String, dynamic>) ?DateTime.tryParse('${match['matchDate']}'),
    ]..sort();
    return GenerateScheduleResult(
      matchCount: matches.length,
      firstDate: dates.firstOrNull,
      lastDate: dates.lastOrNull,
    );
  }
}
