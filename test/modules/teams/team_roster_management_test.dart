import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/modules/teams/data/datasource/teams_service.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/modules/teams/data/providers/active_team_notifier.dart';
import 'package:sport_platform/modules/teams/presentation/pages/teams_page.dart';
import 'package:sport_platform/modules/users/data/providers/account_capabilities_notifier.dart';
import 'package:sport_platform/modules/users/domain/enums/account_capability.dart';

import '../../support/fake_capabilities.dart';
import '../../support/real_translations.dart';

/// El dirigente de equipo invita jugadores a SU equipo y saca a los que ya no deben estar; quien no lo es no ve nada de eso.
const _team = TeamModel(id: 'team-1', name: 'Los Tigres');

PlayerModel _member(String id, String firstName, {bool isCaptain = false}) =>
    PlayerModel(id: id, firstName: firstName, lastName: 'Gómez', email: '$id@email.com', teamId: 'team-1', teamName: 'Los Tigres', isCaptain: isCaptain);

/// El backend de mentira: Ana (quien mira) juega en Los Tigres con Luis (el capitán) y Eva. Anota lo que se le pide.
class _FakePlayersService extends PlayersService {
  final List<PlayerModel> squad = [_member('ana', 'Ana'), _member('luis', 'Luis', isCaptain: true), _member('eva', 'Eva')];
  final List<({String email, String teamId})> invitations = [];
  final List<({String playerId, String? teamId})> takenOut = [];
  DioException? inviteRejection;
  bool failsToTakeOut = false;

  @override
  Future<PlayerModel?> getCurrent() async {
    final me = squad.firstWhere((player) => player.id == 'ana');
    return PlayerModel(id: me.id, firstName: 'Ana', lastName: 'Gómez', email: me.email, teamId: 'team-1', teamName: 'Los Tigres');
  }

  @override
  Future<List<PlayerModel>> getByTeamId(String teamId) async => List.of(squad);

  @override
  Future<void> invite({required String email, required String teamId}) async {
    final rejection = inviteRejection;
    if (rejection != null) throw rejection;
    invitations.add((email: email, teamId: teamId));
  }

  @override
  Future<PlayerModel> removeFromTeam(String playerId, {String? teamId}) async {
    if (failsToTakeOut) throw Exception('sin red');
    takenOut.add((playerId: playerId, teamId: teamId));
    final removed = squad.firstWhere((player) => player.id == playerId);
    squad.remove(removed);
    return removed;
  }
}

class _FakeTeamsService extends TeamsService {
  @override
  Future<TeamModel?> getById(String id) async => _team;
}

const _menuItem = MenuItemModel(id: 'menu-teams', name: 'Equipo');

Future<void> _openTeamsPage(WidgetTester tester, _FakePlayersService players, {required Set<AccountCapability> capabilities}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  getIt.registerSingleton<PlayersService>(players);
  getIt.registerSingleton<TeamsService>(_FakeTeamsService());
  getIt.registerSingleton<ActiveTeamNotifier>(ActiveTeamNotifier());
  getIt.registerSingleton<AccountCapabilitiesNotifier>(capabilitiesNotifierOf(capabilities));
  await pumpWithRealTranslations(tester, home: (_) => const TeamsPage(item: _menuItem));
  await tester.pumpAndSettle();
}

/// Avanza la pantalla alternando fotogramas con turnos del bucle real: la lectura de la plantilla que sigue a un cambio
/// espera lo que la zona de tiempo real dejó pendiente, y `pumpAndSettle` solo no le da el turno.
Future<void> _settleAfterReload(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await tester.pumpAndSettle();
}

Finder _takeOutButton(String name) => find.byTooltip('Sacar a $name Gómez del equipo');

Finder get _inviteButton => find.widgetWithText(FilledButton, 'Invitar jugador');

const _managerCapabilities = {AccountCapability.manageTeamRoster};

void main() {
  setUpAll(initRealTranslations);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(getIt.reset);

  group('quien no es dirigente', () {
    testWidgets('no ve invitar ni sacar jugadores: solo la plantilla y abandonar el equipo', (tester) async {
      await _openTeamsPage(tester, _FakePlayersService(), capabilities: const {});

      expect(find.text('Luis Gómez'), findsOneWidget);
      expect(_inviteButton, findsNothing);
      expect(_takeOutButton('Luis'), findsNothing);
      expect(_takeOutButton('Eva'), findsNothing);
      expect(find.widgetWithText(TextButton, 'Abandonar equipo'), findsOneWidget);
    });

    testWidgets('quien puede avisar de un problema con un resultado pero no gestiona la plantilla tampoco los ve', (tester) async {
      await _openTeamsPage(tester, _FakePlayersService(), capabilities: const {AccountCapability.openMatchDisputes});

      expect(_inviteButton, findsNothing);
      expect(_takeOutButton('Eva'), findsNothing);
    });
  });

  group('el dirigente', () {
    testWidgets('ve «Invitar jugador» y puede sacar a sus compañeros, pero no a sí mismo', (tester) async {
      await _openTeamsPage(tester, _FakePlayersService(), capabilities: _managerCapabilities);

      expect(_inviteButton, findsOneWidget);
      expect(_takeOutButton('Luis'), findsOneWidget);
      expect(_takeOutButton('Eva'), findsOneWidget);
      // Para irse está «Abandonar equipo», que además avisa de lo que se pierde.
      expect(find.byTooltip('Sacar a Ana Gómez del equipo'), findsNothing);
      expect(find.widgetWithText(TextButton, 'Abandonar equipo'), findsOneWidget);
    });

    testWidgets('invita por correo: la hoja se cierra, avisa y la plantilla no cambia hasta que acepte', (tester) async {
      final players = _FakePlayersService();
      await _openTeamsPage(tester, players, capabilities: _managerCapabilities);

      await tester.tap(_inviteButton);
      await tester.pumpAndSettle();
      expect(find.text('Invitar a Los Tigres'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), ' nuevo@email.com ');
      await tester.tap(find.text('Enviar invitación'));
      await tester.pumpAndSettle();

      expect(players.invitations, [(email: 'nuevo@email.com', teamId: 'team-1')]);
      expect(find.text('Invitar a Los Tigres'), findsNothing);
      expect(find.text('Invitación enviada a nuevo@email.com.'), findsOneWidget);
      expect(find.text('Eva Gómez'), findsOneWidget);
    });

    testWidgets('si la categoría no admite a esa persona, la hoja sigue abierta con el aviso y no hay mensaje de éxito', (tester) async {
      final players = _FakePlayersService()
        ..inviteRejection = DioException(
          requestOptions: RequestOptions(path: '/players/invite-register'),
          response: Response(requestOptions: RequestOptions(path: '/players/invite-register'), statusCode: 400, data: {'message': 'CANNOT_INVITE'}),
        );
      await _openTeamsPage(tester, players, capabilities: _managerCapabilities);

      await tester.tap(_inviteButton);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'nuevo@email.com');
      await tester.tap(find.text('Enviar invitación'));
      await tester.pumpAndSettle();

      expect(find.text('No se puede invitar a esa persona a este equipo.'), findsOneWidget);
      expect(find.text('Invitar a Los Tigres'), findsOneWidget);
      expect(find.textContaining('Invitación enviada'), findsNothing);
    });

    testWidgets('sacar a un jugador pide confirmación con su nombre y, si cancela, no lo saca', (tester) async {
      final players = _FakePlayersService();
      await _openTeamsPage(tester, players, capabilities: _managerCapabilities);

      await tester.tap(_takeOutButton('Eva'));
      await tester.pumpAndSettle();

      expect(find.text('¿Sacar a Eva Gómez del equipo?'), findsOneWidget);
      expect(find.textContaining('Dejará de ser parte de Los Tigres'), findsOneWidget);
      expect(find.textContaining('Es el capitán'), findsNothing);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(players.takenOut, isEmpty);
      expect(find.text('Eva Gómez'), findsOneWidget);
    });

    testWidgets('al confirmar lo saca de ese equipo, avisa y la plantilla se actualiza sin él', (tester) async {
      final players = _FakePlayersService();
      await _openTeamsPage(tester, players, capabilities: _managerCapabilities);

      await tester.tap(_takeOutButton('Eva'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sacar'));
      await _settleAfterReload(tester);

      expect(players.takenOut, [(playerId: 'eva', teamId: 'team-1')]);
      expect(find.text('Eva Gómez ya no está en el equipo.'), findsOneWidget);
      expect(find.text('Eva Gómez'), findsNothing);
      expect(find.text('Luis Gómez'), findsOneWidget);
    });

    testWidgets('al sacar al capitán se le avisa que el equipo se queda sin capitán hasta que el organizador designe otro', (tester) async {
      await _openTeamsPage(tester, _FakePlayersService(), capabilities: _managerCapabilities);

      await tester.tap(_takeOutButton('Luis'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Es el capitán: el equipo se quedará sin capitán'), findsOneWidget);
    });

    testWidgets('si falla, avisa y el jugador sigue en la plantilla', (tester) async {
      final players = _FakePlayersService()..failsToTakeOut = true;
      await _openTeamsPage(tester, players, capabilities: _managerCapabilities);

      await tester.tap(_takeOutButton('Eva'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sacar'));
      await _settleAfterReload(tester);

      expect(find.text('No se pudo sacar al jugador. Inténtalo de nuevo.'), findsOneWidget);
      expect(find.text('Eva Gómez'), findsOneWidget);
    });
  });
}
