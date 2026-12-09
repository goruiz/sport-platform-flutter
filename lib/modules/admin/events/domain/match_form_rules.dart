import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_team_registration_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Un equipo del evento como opción del formulario de partido.
class MatchTeamOption {
  final String id;
  final String name;

  /// Falso para un equipo que jugó un partido del evento pero se quitó después.
  final bool isRegistered;

  const MatchTeamOption({required this.id, required this.name, required this.isRegistered});
}

/// Los equipos que ofrece el formulario: los inscritos (por nombre) y, si se edita un partido, los suyos que ya no lo estén,
/// para que el formulario pueda mostrarlos y conservarlos.
List<MatchTeamOption> buildMatchTeamOptions({
  required List<EventTeamRegistration> registeredTeams,
  required Map<String, String> teamNamesById,
  required String unknownTeamName,
  MatchModel? matchToEdit,
}) {
  final registered = [
    for (final team in registeredTeams) MatchTeamOption(id: team.teamId, name: team.teamName, isRegistered: true),
  ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  final registeredIds = {for (final team in registeredTeams) team.teamId};
  final unregisteredIds = {
    for (final id in [matchToEdit?.homeTeamId, matchToEdit?.awayTeamId])
      if (id != null && id.isNotEmpty && !registeredIds.contains(id)) id,
  };
  return [
    ...registered,
    for (final id in unregisteredIds) MatchTeamOption(id: id, name: teamNamesById[id] ?? unknownTeamName, isRegistered: false),
  ];
}

/// Lo que el administrador eligió en el formulario.
class MatchFormValues {
  final String homeTeamId;
  final String awayTeamId;
  final DateTime matchDate;
  final String? courtId;
  final String location;
  final MatchStatus? status;

  const MatchFormValues({
    required this.homeTeamId,
    required this.awayTeamId,
    required this.matchDate,
    this.courtId,
    this.location = '',
    this.status,
  });
}

/// El alta no admite estado ni marcador (nace programado).
Map<String, dynamic> buildCreateMatchRequest(String eventId, MatchFormValues values) => {
      'eventId': eventId,
      'homeTeamId': values.homeTeamId,
      'awayTeamId': values.awayTeamId,
      'matchDate': DateFormatters.apiDateTime(values.matchDate),
      'location': _blankToNull(values.location),
      'courtId': values.courtId,
    };

/// El backend ignora lo que va en null al editar: el lugar solo se borra enviando un texto vacío y la cancha no se quita una
/// vez puesta. Por eso solo viaja lo que se quiere cambiar. Un partido que ya empezó solo cambia de estado.
Map<String, dynamic> buildUpdateMatchRequest(MatchFormValues values, MatchModel match, {required bool isDataLocked}) {
  final status = _statusIfChanged(values.status, match);
  if (isDataLocked) return {'status': status?.apiValue};
  return {
    'homeTeamId': values.homeTeamId,
    'awayTeamId': values.awayTeamId,
    'matchDate': DateFormatters.apiDateTime(values.matchDate),
    'location': buildLocationForUpdate(values.location, match),
    'courtId': values.courtId,
    'status': status?.apiValue,
  };
}

/// El lugar que se borró viaja como texto vacío (un null no cambiaría nada); uno que el partido nunca tuvo viaja como null.
String? buildLocationForUpdate(String typedLocation, MatchModel match) {
  final location = typedLocation.trim();
  if (location.isNotEmpty) return location;
  final hadLocation = match.location != null && match.location!.isNotEmpty;
  return hadLocation ? '' : null;
}

/// Solo se envía un estado que el administrador cambió: uno intacto se deja fuera para que el backend decida (él finaliza el
/// partido al registrar el resultado cuando terminó, en vez de conservar el «programado» con que arrancó el formulario).
MatchStatus? _statusIfChanged(MatchStatus? selected, MatchModel match) =>
    selected == null || selected == match.status ? null : selected;

/// ¿El administrador no cambió el estado? (Un partido con los datos fijos no tiene nada que guardar entonces.)
bool isStatusUnchanged(MatchStatus? selected, MatchModel match) => _statusIfChanged(selected, match) == null;

String? _blankToNull(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty ? null : trimmed;
}
