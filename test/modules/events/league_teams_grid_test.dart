import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/models/team_event_model.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/widgets/league_teams_grid.dart';

import '../../support/real_translations.dart';

const _teamName = 'Los Tigres';

final _team = TeamEventModel(
  id: 'registration-1',
  teamId: 'team-1',
  teamName: _teamName,
  eventId: 'event-1',
  createdAt: DateTime(2026, 10, 1),
);

void main() {
  setUpAll(initRealTranslations);

  testWidgets('el jugador solo ve el equipo: sin botones de plantilla ni de quitarlo del evento', (tester) async {
    await pumpWithRealTranslations(
      tester,
      home: (_) => Scaffold(body: LeagueTeamsGrid(teams: [_team], onOpen: (_) {})),
    );

    expect(find.text(_teamName), findsOneWidget);
    expect(find.byIcon(Icons.manage_accounts_outlined), findsNothing);
    expect(find.byIcon(Icons.remove_circle_outline), findsNothing);
  });

  testWidgets('tocar un equipo abre su detalle en el evento', (tester) async {
    final openedTeams = <TeamEventModel>[];
    await pumpWithRealTranslations(
      tester,
      home: (_) => Scaffold(body: LeagueTeamsGrid(teams: [_team], onOpen: openedTeams.add)),
    );

    await tester.tap(find.text(_teamName));
    await tester.pump();

    expect(openedTeams, [_team]);
  });
}
