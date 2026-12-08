import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/network/api_error_codes.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/modules/teams/domain/team_roster_rules.dart';

ApiErrorCodes _rejectedWith(String code) => ApiErrorCodes.of(
      DioException(
        requestOptions: RequestOptions(path: '/players/invite-register'),
        response: Response(requestOptions: RequestOptions(path: '/players/invite-register'), statusCode: 400, data: {'message': code}),
      ),
    );

PlayerModel _player({String id = 'luis', String firstName = 'Luis', String lastName = 'Gómez', String email = 'luis@email.com'}) =>
    PlayerModel(id: id, firstName: firstName, lastName: lastName, email: email);

void main() {
  group('TeamRosterError', () {
    test('reconoce cada rechazo por el código que dice el backend', () {
      for (final error in TeamRosterError.values) {
        expect(TeamRosterError.fromBackend(_rejectedWith(error.backendCode)), error);
      }
    });

    test('un código que no es de la plantilla no es uno de estos rechazos', () {
      expect(TeamRosterError.fromBackend(_rejectedWith('EMAIL_ALREADY_REGISTERED')), isNull);
    });

    test('un error sin respuesta (sin conexión) tampoco lo es', () {
      expect(TeamRosterError.fromBackend(ApiErrorCodes.of(Exception('sin red'))), isNull);
    });

    test('cada rechazo se explica con su clave bajo mobile.teams.roster.errors', () {
      expect(TeamRosterError.cannotInvite.translationKey, 'mobile.teams.roster.errors.CANNOT_INVITE');
      expect(TeamRosterError.notAllowedForTeam.translationKey, 'mobile.teams.roster.errors.NOT_ALLOWED_FOR_TEAM');
      expect(TeamRosterError.teamInactive.translationKey, 'mobile.teams.roster.errors.TEAM_INACTIVE');
    });
  });

  group('canTakeOutOfTeam', () {
    test('el dirigente puede sacar a cualquier compañero', () {
      expect(canTakeOutOfTeam(isTeamManager: true, member: _player(), myPlayerId: 'ana'), isTrue);
    });

    test('no puede sacarse a sí mismo: para irse está «Abandonar equipo»', () {
      expect(canTakeOutOfTeam(isTeamManager: true, member: _player(id: 'ana'), myPlayerId: 'ana'), isFalse);
    });

    test('quien no es dirigente no saca a nadie', () {
      expect(canTakeOutOfTeam(isTeamManager: false, member: _player(), myPlayerId: 'ana'), isFalse);
    });
  });

  group('playerDisplayName', () {
    test('es su nombre completo', () {
      expect(playerDisplayName(_player()), 'Luis Gómez');
    });

    test('sin nombre (la cuenta aún no completó su perfil) es su correo', () {
      expect(playerDisplayName(_player(firstName: '', lastName: '')), 'luis@email.com');
    });

    test('un nombre de solo espacios cuenta como vacío', () {
      expect(playerDisplayName(_player(firstName: ' ', lastName: ' ')), 'luis@email.com');
    });
  });

  test('el correo se manda sin los espacios que deja pegarlo de otra parte', () {
    expect(normalizeInvitedEmail('  luis@email.com '), 'luis@email.com');
  });
}
