import 'package:sport_platform/modules/admin/home/domain/admin_dashboard_data.dart';
import 'package:sport_platform/modules/admin/competition/domain/match_progress.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';

class AdminDashboardSummary {
  final int totalEvents;
  final int activeEvents;
  final int upcomingEvents;
  final int finishedEvents;
  final int totalTeams;
  final int activeTeams;
  final int totalMatches;
  final int matchesToday;
  final int matchesTodayNotStarted;
  final int awaitingResults;
  final int totalGoals;
  final int? totalCourts;
  final int? totalComplexes;
  final int? totalUsers;
  final int? upcomingHolidays;
  final int? totalAuditEntries;
  final Map<MatchProgress, int> matchesByProgress;

  const AdminDashboardSummary({
    required this.totalEvents,
    required this.activeEvents,
    required this.upcomingEvents,
    required this.finishedEvents,
    required this.totalTeams,
    required this.activeTeams,
    required this.totalMatches,
    required this.matchesToday,
    required this.matchesTodayNotStarted,
    required this.awaitingResults,
    required this.totalGoals,
    required this.totalCourts,
    required this.totalComplexes,
    required this.totalUsers,
    required this.upcomingHolidays,
    required this.totalAuditEntries,
    required this.matchesByProgress,
  });
}

AdminDashboardSummary buildAdminDashboardSummary(AdminDashboardData data, {required DateTime now}) {
  final progressCounts = {for (final progress in MatchProgress.values) progress: 0};
  final todayMatches = <({DateTime date, MatchProgress progress})>[];
  var awaitingResults = 0;
  var totalGoals = 0;
  final today = DateTime(now.year, now.month, now.day);

  for (final match in data.matches) {
    final progress = classifyMatch(match, now);
    progressCounts[progress] = progressCounts[progress]! + 1;
    if (progress == MatchProgress.awaitingResult) awaitingResults++;
    if (progress == MatchProgress.played && match.hasScore) {
      totalGoals += match.homeScore! + match.awayScore!;
    }

    final date = match.matchDate;
    final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
    if (isToday && progress != MatchProgress.onHold && progress != MatchProgress.cancelled) {
      todayMatches.add((date: date, progress: progress));
    }
  }
  todayMatches.sort((a, b) => a.date.compareTo(b.date));

  final todayNotStarted = todayMatches.where((match) => match.progress == MatchProgress.toPlay).length;
  final activeEvents = data.events.where((event) => event.status == EventStatus.active).length;
  final upcomingEvents = data.events.where((event) => event.status == EventStatus.upcoming).length;
  final finishedEvents = data.events.where((event) => event.status == EventStatus.finished).length;
  final complexIds = data.courts?.map((court) => court.sportComplexId).whereType<String>().toSet();
  final todayStart = DateTime(now.year, now.month, now.day);
  final upcomingHolidays = data.holidays?.where((holiday) => holiday.recurring || !holiday.lastDay.isBefore(todayStart)).length;

  return AdminDashboardSummary(
    totalEvents: data.events.length,
    activeEvents: activeEvents,
    upcomingEvents: upcomingEvents,
    finishedEvents: finishedEvents,
    totalTeams: data.teams.length,
    activeTeams: data.teams.where((team) => team.status?.toUpperCase() == 'ACTIVE').length,
    totalMatches: data.matches.length,
    matchesToday: todayMatches.length,
    matchesTodayNotStarted: todayNotStarted,
    awaitingResults: awaitingResults,
    totalGoals: totalGoals,
    totalCourts: data.courts?.length,
    totalComplexes: complexIds?.length,
    totalUsers: data.users == null ? null : data.users!.owners + data.users!.admins + data.users!.appUsers,
    upcomingHolidays: upcomingHolidays,
    totalAuditEntries: data.audit?.totalElements,
    matchesByProgress: Map.unmodifiable(progressCounts),
  );
}
