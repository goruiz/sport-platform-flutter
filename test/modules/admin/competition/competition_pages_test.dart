import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/competition_data_service.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/event_rankings_service.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/team_and_user_reports_service.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_data.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_event.dart';
import 'package:sport_platform/modules/admin/competition/data/models/standing_entry.dart';
import 'package:sport_platform/modules/admin/competition/data/models/team_report_line.dart';
import 'package:sport_platform/modules/admin/competition/data/models/users_report.dart';
import 'package:sport_platform/modules/admin/competition/presentation/pages/admin_matches_page.dart';
import 'package:sport_platform/modules/admin/competition/presentation/pages/admin_rankings_page.dart';
import 'package:sport_platform/modules/admin/competition/presentation/pages/admin_reports_page.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

import '../../../support/real_translations.dart';

const _menuItem = MenuItemModel(id: 'competition', name: 'Competition');

class _CompetitionDataStub extends CompetitionDataService {
  final CompetitionData data;
  final bool failFirst;
  int calls = 0;

  _CompetitionDataStub(this.data, {this.failFirst = false});

  @override
  Future<CompetitionData> load({
    required bool withActivity,
    required bool withOrganizations,
  }) async {
    calls++;
    if (failFirst && calls == 1) throw StateError('failed request');
    return data;
  }
}

class _RankingsStub extends EventRankingsService {
  final EventRankings rankings;

  _RankingsStub(this.rankings);

  @override
  Future<EventRankings> load(String eventId) async => rankings;
}

class _ReportsStub extends TeamAndUserReportsService {
  int teamReads = 0;
  int userReads = 0;

  @override
  Future<List<TeamReportLine>> getTeamLines() async {
    teamReads++;
    return const [];
  }

  @override
  Future<UsersReport> getUsersReport() async {
    userReads++;
    return const UsersReport(
      owners: 0,
      admins: 0,
      appUsers: 0,
      suspendedOwners: 0,
      suspendedAdmins: 0,
      suspendedAppUsers: 0,
      suspendedAccounts: 0,
      verifiedEmails: 0,
      unverifiedEmails: 0,
      accountsByMonth: [],
      accountsByOrganization: [],
      playersWithTeam: 0,
      playersWithoutTeam: 0,
    );
  }
}

void main() {
  setUpAll(initRealTranslations);

  testWidgets('matches page renders API-provided event and team details', (
    tester,
  ) async {
    final event = CompetitionEvent(id: 'event-1', name: 'Spring league');
    final match = MatchModel(
      id: 'match-1',
      homeTeamId: 'home',
      awayTeamId: 'away',
      homeTeamName: 'North',
      awayTeamName: 'South',
      eventId: event.id,
      eventName: event.name,
      matchDate: DateTime.now().add(const Duration(days: 1)),
      createdAt: DateTime.now(),
      status: MatchStatus.scheduled,
    );
    final data = CompetitionData(events: [event], matches: [match]);

    await pumpWithRealTranslations(
      tester,
      home: (_) => AdminMatchesPage(
        item: _menuItem,
        dataService: _CompetitionDataStub(data),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('North'), findsOneWidget);
    expect(find.textContaining('Spring league'), findsWidgets);
  });

  testWidgets('matches page exposes a retry after the first request fails', (
    tester,
  ) async {
    final service = _CompetitionDataStub(
      const CompetitionData(events: []),
      failFirst: true,
    );
    await pumpWithRealTranslations(
      tester,
      home: (_) => AdminMatchesPage(item: _menuItem, dataService: service),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No se pudo cargar la información. Revisa tu conexión e inténtalo de nuevo.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(service.calls, 2);
    expect(find.text('Aún no hay partidos'), findsOneWidget);
  });

  testWidgets(
    'rankings page displays returned standings and offers pagination',
    (tester) async {
      final event = CompetitionEvent(id: 'event-1', name: 'Spring league');
      final data = CompetitionData(events: [event]);
      final standings = [
        for (var index = 1; index <= 11; index++)
          StandingEntry(
            position: index,
            teamId: 'team-$index',
            teamName: 'Team $index',
            played: 1,
            won: 1,
            drawn: 0,
            lost: 0,
            goalsFor: 1,
            goalsAgainst: 0,
            goalDifference: 1,
            points: 3,
          ),
      ];

      await pumpWithRealTranslations(
        tester,
        home: (_) => AdminRankingsPage(
          item: _menuItem,
          dataService: _CompetitionDataStub(data),
          rankingsService: _RankingsStub(
            EventRankings(standings: standings, playerStats: const []),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1. Team 1'), findsOneWidget);
      expect(find.text('11. Team 11'), findsNothing);
      await tester.tap(find.byTooltip('Siguiente'));
      await tester.pumpAndSettle();
      expect(find.text('11. Team 11'), findsOneWidget);
    },
  );

  testWidgets('reports loads view-specific data only after selecting its tab', (
    tester,
  ) async {
    final reports = _ReportsStub();
    await pumpWithRealTranslations(
      tester,
      home: (_) => AdminReportsPage(
        item: _menuItem,
        dataService: _CompetitionDataStub(const CompetitionData(events: [])),
        reportsService: reports,
      ),
    );
    await tester.pumpAndSettle();

    expect(reports.teamReads, 0);
    expect(reports.userReads, 0);
    await tester.tap(find.text('Equipos'));
    await tester.pumpAndSettle();
    expect(reports.teamReads, 1);
    expect(reports.userReads, 0);
  });
}
