import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/audit/data/models/audit_entry_model.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_event.dart';
import 'package:sport_platform/modules/admin/competition/domain/match_progress.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_dashboard_data.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_dashboard_summary.dart';
import 'package:sport_platform/modules/admin/holidays/data/models/holiday_model.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_counts_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

void main() {
  final now = DateTime(2026, 6, 12, 12);

  test(
    'summarizes resources and excludes cancelled/held matches from today and goals',
    () {
      final data = AdminDashboardData(
        events: const [
          CompetitionEvent(id: 'active', status: EventStatus.active),
          CompetitionEvent(id: 'upcoming', status: EventStatus.upcoming),
          CompetitionEvent(id: 'finished', status: EventStatus.finished),
          CompetitionEvent(id: 'cancelled', status: EventStatus.cancelled),
        ],
        teams: const [
          TeamModel(id: 'active', name: 'Active', status: 'ACTIVE'),
          TeamModel(id: 'inactive', name: 'Inactive', status: 'SUSPENDED'),
        ],
        matches: [
          _match(
            id: 'awaiting',
            date: DateTime(2026, 6, 12, 10),
            status: MatchStatus.finished,
          ),
          _match(id: 'upcoming', date: DateTime(2026, 6, 12, 18)),
          _match(
            id: 'cancelled',
            date: DateTime(2026, 6, 12, 11),
            status: MatchStatus.cancelled,
            homeScore: 4,
            awayScore: 2,
          ),
          _match(
            id: 'held',
            date: DateTime(2026, 6, 12, 11),
            status: MatchStatus.suspended,
            homeScore: 3,
            awayScore: 1,
          ),
          _match(
            id: 'played',
            date: DateTime(2026, 6, 11, 10),
            status: MatchStatus.finished,
            homeScore: 2,
            awayScore: 1,
          ),
        ],
        courts: const [
          ComplexCourtModel(
            id: 'court-1',
            name: 'A',
            sportComplexId: 'complex-1',
          ),
          ComplexCourtModel(
            id: 'court-2',
            name: 'B',
            sportComplexId: 'complex-1',
          ),
          ComplexCourtModel(
            id: 'court-3',
            name: 'C',
            sportComplexId: 'complex-2',
          ),
        ],
        holidays: [
          HolidayModel(
            id: 'recurring',
            name: 'Annual',
            date: DateTime(2020),
            endDate: DateTime(2020),
            recurring: true,
          ),
          HolidayModel(
            id: 'future',
            name: 'Future',
            date: DateTime(2026, 7),
            endDate: DateTime(2026, 7),
            recurring: false,
          ),
          HolidayModel(
            id: 'past',
            name: 'Past',
            date: DateTime(2025),
            endDate: DateTime(2025),
            recurring: false,
          ),
        ],
        users: const UserCountsModel(owners: 2, admins: 3, appUsers: 10),
        audit: const PageResult<AuditEntryModel>(
          content: [],
          page: 0,
          size: 5,
          totalElements: 37,
          totalPages: 8,
        ),
      );

      final summary = buildAdminDashboardSummary(data, now: now);

      expect(summary.totalEvents, 4);
      expect(summary.activeEvents, 1);
      expect(summary.upcomingEvents, 1);
      expect(summary.finishedEvents, 1);
      expect(summary.activeTeams, 1);
      expect(summary.totalTeams, 2);
      expect(summary.totalMatches, 5);
      expect(summary.matchesToday, 2);
      expect(summary.matchesTodayNotStarted, 1);
      expect(summary.awaitingResults, 1);
      expect(summary.totalGoals, 3);
      expect(summary.matchesByProgress[MatchProgress.cancelled], 1);
      expect(summary.matchesByProgress[MatchProgress.onHold], 1);
      expect(summary.totalCourts, 3);
      expect(summary.totalComplexes, 2);
      expect(summary.totalUsers, 15);
      expect(summary.upcomingHolidays, 2);
      expect(summary.totalAuditEntries, 37);
    },
  );

  test(
    'leaves optional resource totals unknown when their endpoints were unavailable',
    () {
      const data = AdminDashboardData(events: [], teams: [], matches: []);

      final summary = buildAdminDashboardSummary(data, now: now);

      expect(summary.totalCourts, isNull);
      expect(summary.totalComplexes, isNull);
      expect(summary.totalUsers, isNull);
      expect(summary.upcomingHolidays, isNull);
      expect(summary.totalAuditEntries, isNull);
    },
  );
}

MatchModel _match({
  required String id,
  required DateTime date,
  MatchStatus status = MatchStatus.scheduled,
  int? homeScore,
  int? awayScore,
}) => MatchModel(
  id: id,
  homeTeamId: 'home',
  awayTeamId: 'away',
  matchDate: date,
  status: status,
  homeScore: homeScore,
  awayScore: awayScore,
  createdAt: DateTime(2026),
);
