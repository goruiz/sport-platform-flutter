import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/teams/data/providers/team_roster_actions.dart';

/// Cliente que no sale a la red: anota la petición y, si se le pide, la rechaza como lo haría el backend.
class _ScriptedDioClient extends DioClient {
  final DioException? rejection;
  final List<String> calls = [];
  Object? lastBody;

  _ScriptedDioClient({this.rejection});

  @override
  Future<Response> post(String path, {dynamic data}) async {
    calls.add('POST $path');
    lastBody = data;
    return _answer(path);
  }

  @override
  Future<Response> patch(String path, {dynamic data}) async {
    calls.add('PATCH $path');
    return _answer(path);
  }

  Response _answer(String path) {
    final rejection = this.rejection;
    if (rejection != null) throw rejection;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: {
        'success': true,
        'data': {'id': 'luis', 'firstName': 'Luis', 'lastName': 'Gómez', 'email': 'luis@email.com', 'isCaptain': false},
      },
    );
  }
}

DioException _rejectedWith(int status, String message) => DioException(
      requestOptions: RequestOptions(path: '/players'),
      response: Response(requestOptions: RequestOptions(path: '/players'), statusCode: status, data: {'message': message}),
    );

TeamRosterActions _actionsWith(_ScriptedDioClient client) => TeamRosterActions(PlayersService(client: client));

void main() {
  group('invite', () {
    test('manda el correo y el equipo a invite-register, y sale bien sin ningún problema', () async {
      final client = _ScriptedDioClient();

      final problem = await _actionsWith(client).invite(teamId: 'team-1', email: 'luis@email.com');

      expect(problem, isNull);
      expect(client.calls, ['POST ${ApiEndpoints.playersInviteRegister}']);
      expect(client.lastBody, {'email': 'luis@email.com', 'teamId': 'team-1'});
    });

    test('quita los espacios del correo antes de mandarlo', () async {
      final client = _ScriptedDioClient();

      await _actionsWith(client).invite(teamId: 'team-1', email: '  luis@email.com ');

      expect(client.lastBody, {'email': 'luis@email.com', 'teamId': 'team-1'});
    });

    test('si la categoría no admite a esa persona, devuelve el texto genérico que no revela el motivo', () async {
      final client = _ScriptedDioClient(rejection: _rejectedWith(400, 'CANNOT_INVITE'));

      final problem = await _actionsWith(client).invite(teamId: 'team-1', email: 'luis@email.com');

      expect(problem, 'mobile.teams.roster.errors.CANNOT_INVITE');
    });

    test('si no es el dirigente de ese equipo, lo dice', () async {
      final client = _ScriptedDioClient(rejection: _rejectedWith(403, 'NOT_ALLOWED_FOR_TEAM'));

      final problem = await _actionsWith(client).invite(teamId: 'team-1', email: 'luis@email.com');

      expect(problem, 'mobile.teams.roster.errors.NOT_ALLOWED_FOR_TEAM');
    });

    test('si el equipo está inactivo, lo dice', () async {
      final client = _ScriptedDioClient(rejection: _rejectedWith(400, 'TEAM_INACTIVE'));

      final problem = await _actionsWith(client).invite(teamId: 'team-1', email: 'luis@email.com');

      expect(problem, 'mobile.teams.roster.errors.TEAM_INACTIVE');
    });

    test('un fallo que no es de la plantilla (sin conexión, un código que no conoce) cae en el aviso genérico', () async {
      final offline = _ScriptedDioClient(rejection: DioException(requestOptions: RequestOptions(path: '/players'), type: DioExceptionType.connectionError));
      final unknown = _ScriptedDioClient(rejection: _rejectedWith(400, 'ALGO_NUEVO'));

      expect(await _actionsWith(offline).invite(teamId: 'team-1', email: 'luis@email.com'), LocaleKeys.mobile_teams_roster_error);
      expect(await _actionsWith(unknown).invite(teamId: 'team-1', email: 'luis@email.com'), LocaleKeys.mobile_teams_roster_error);
    });
  });

  group('takeOut', () {
    test('saca al jugador de ese equipo y de ningún otro, y sale bien sin ningún problema', () async {
      final client = _ScriptedDioClient();

      final problem = await _actionsWith(client).takeOut(teamId: 'team-1', playerId: 'luis');

      expect(problem, isNull);
      expect(client.calls, ['PATCH /players/luis/remove-from-team?teamId=team-1']);
    });

    test('si no es el dirigente de ese equipo, lo dice', () async {
      final client = _ScriptedDioClient(rejection: _rejectedWith(403, 'NOT_ALLOWED_FOR_TEAM'));

      final problem = await _actionsWith(client).takeOut(teamId: 'team-1', playerId: 'luis');

      expect(problem, 'mobile.teams.roster.errors.NOT_ALLOWED_FOR_TEAM');
    });

    test('un fallo que no es de la plantilla cae en el aviso de no poder sacarlo', () async {
      final client = _ScriptedDioClient(rejection: DioException(requestOptions: RequestOptions(path: '/players'), type: DioExceptionType.connectionError));

      final problem = await _actionsWith(client).takeOut(teamId: 'team-1', playerId: 'luis');

      expect(problem, LocaleKeys.mobile_teams_roster_remove_error);
    });
  });
}
