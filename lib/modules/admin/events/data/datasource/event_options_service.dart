import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_format_option.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_venue.dart';
import 'package:sport_platform/modules/courts/data/models/court_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Lo que el formulario y el espacio de un evento eligen de otros catálogos, solo para leerlos: los formatos, los
/// complejos con sus canchas y los equipos. Cada uno se gestiona en su propia pantalla.
class EventOptionsService {
  final DioClient _client;

  EventOptionsService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<EventFormatOption>> getFormats() async {
    final rows = await _readRows(ApiEndpoints.eventFormats);
    return rows.map(EventFormatOption.fromJson).toList();
  }

  /// Todos los equipos que ve quien llama, para inscribirlos en un evento.
  Future<List<TeamModel>> getTeams() async {
    final rows = await _readRows(ApiEndpoints.teams);
    return rows.map(TeamModel.fromJson).toList();
  }

  /// Los complejos con cuántas canchas tiene cada uno. Si cualquiera de las dos lecturas falla lanza el error: quien lo usa
  /// decide qué hacer sin una lista a medias.
  Future<List<EventVenue>> getVenues() async {
    final results = await Future.wait([_readRows(ApiEndpoints.sportComplexes), _readRows(ApiEndpoints.courts)]);
    final courtCounts = <String, int>{};
    for (final court in results[1].map(CourtModel.fromJson)) {
      final venueId = court.sportComplexId;
      if (venueId != null) courtCounts[venueId] = (courtCounts[venueId] ?? 0) + 1;
    }
    return [
      for (final row in results[0]) EventVenue.fromJson(row, courtCount: courtCounts[row['id']?.toString()] ?? 0),
    ];
  }

  Future<List<Map<String, dynamic>>> _readRows(String path) async {
    final response = await _client.get(path);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().toList();
  }
}
