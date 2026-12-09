import 'package:sport_platform/core/network/json_reader.dart';

enum AdminDisputeStatus {
  open('OPEN'),
  accepted('ACCEPTED'),
  rejected('REJECTED');

  const AdminDisputeStatus(this.apiValue);

  final String apiValue;

  static AdminDisputeStatus? fromApi(String? value) {
    for (final status in values) {
      if (status.apiValue == value) return status;
    }
    return null;
  }
}

class AdminDisputeModel {
  final String id;
  final String matchId;
  final AdminDisputeStatus status;
  final String? teamName;
  final String reason;
  final int? proposedHomeScore;
  final int? proposedAwayScore;
  final String? openedByName;
  final DateTime? createdAt;
  final String? resolutionNote;
  final String? resolvedByName;
  final DateTime? resolvedAt;
  final String? eventName;
  final String? homeTeamName;
  final String? awayTeamName;
  final DateTime? matchDate;
  final int? homeScore;
  final int? awayScore;
  final int? homePenaltyScore;
  final int? awayPenaltyScore;

  const AdminDisputeModel({
    required this.id,
    required this.matchId,
    required this.status,
    required this.reason,
    this.teamName,
    this.proposedHomeScore,
    this.proposedAwayScore,
    this.openedByName,
    this.createdAt,
    this.resolutionNote,
    this.resolvedByName,
    this.resolvedAt,
    this.eventName,
    this.homeTeamName,
    this.awayTeamName,
    this.matchDate,
    this.homeScore,
    this.awayScore,
    this.homePenaltyScore,
    this.awayPenaltyScore,
  });

  factory AdminDisputeModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'disputa');
    final status = AdminDisputeStatus.fromApi(reader.requiredString('status'));
    if (status == null) throw const FormatException('Unknown dispute status');
    return AdminDisputeModel(
      id: reader.requiredString('id'),
      matchId: reader.requiredString('matchId'),
      status: status,
      teamName: reader.optionalString('teamName'),
      reason: reader.textOrEmpty('reason'),
      proposedHomeScore: reader.optionalInt('proposedHomeScore'),
      proposedAwayScore: reader.optionalInt('proposedAwayScore'),
      openedByName: reader.optionalString('openedByName'),
      createdAt: _date(reader.optionalString('createdAt')),
      resolutionNote: reader.optionalString('resolutionNote'),
      resolvedByName: reader.optionalString('resolvedByName'),
      resolvedAt: _date(reader.optionalString('resolvedAt')),
      eventName: reader.optionalString('eventName'),
      homeTeamName: reader.optionalString('homeTeamName'),
      awayTeamName: reader.optionalString('awayTeamName'),
      matchDate: _date(reader.optionalString('matchDate')),
      homeScore: reader.optionalInt('homeScore'),
      awayScore: reader.optionalInt('awayScore'),
      homePenaltyScore: reader.optionalInt('homePenaltyScore'),
      awayPenaltyScore: reader.optionalInt('awayPenaltyScore'),
    );
  }

  String get currentScore => homeScore == null || awayScore == null ? '—' : '$homeScore–$awayScore';

  String? get proposedScore => proposedHomeScore == null || proposedAwayScore == null ? null : '$proposedHomeScore–$proposedAwayScore';

  String? get penaltyScore => homePenaltyScore == null || awayPenaltyScore == null ? null : '$homePenaltyScore–$awayPenaltyScore';

  static DateTime? _date(String? value) => value == null ? null : DateTime.tryParse(value);
}

class AdminDisputeCounts {
  final int all;
  final int open;
  final int accepted;
  final int rejected;

  const AdminDisputeCounts({required this.all, required this.open, required this.accepted, required this.rejected});

  factory AdminDisputeCounts.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'recuento de disputas');
    return AdminDisputeCounts(
      all: reader.requiredInt('all'),
      open: reader.requiredInt('open'),
      accepted: reader.requiredInt('accepted'),
      rejected: reader.requiredInt('rejected'),
    );
  }

  int countFor(AdminDisputeStatus? status) => switch (status) {
        null => all,
        AdminDisputeStatus.open => open,
        AdminDisputeStatus.accepted => accepted,
        AdminDisputeStatus.rejected => rejected,
      };
}

class ResolveAdminDisputeRequest {
  final bool accepted;
  final String? note;
  final int? homeScore;
  final int? awayScore;
  final int? homePenaltyScore;
  final int? awayPenaltyScore;

  const ResolveAdminDisputeRequest({
    required this.accepted,
    this.note,
    this.homeScore,
    this.awayScore,
    this.homePenaltyScore,
    this.awayPenaltyScore,
  });

  Map<String, dynamic> toJson() => {
        'accepted': accepted,
        'note': note,
        if (homeScore != null) 'homeScore': homeScore,
        if (awayScore != null) 'awayScore': awayScore,
        if (homePenaltyScore != null) 'homePenaltyScore': homePenaltyScore,
        if (awayPenaltyScore != null) 'awayPenaltyScore': awayPenaltyScore,
      };
}
