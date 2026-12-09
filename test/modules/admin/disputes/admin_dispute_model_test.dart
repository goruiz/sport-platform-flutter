import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/disputes/data/models/admin_dispute_model.dart';

void main() {
  test(
    'parses the backend dispute response used by the administrator list',
    () {
      final dispute = AdminDisputeModel.fromJson({
        'id': 'd-1',
        'matchId': 'm-1',
        'status': 'OPEN',
        'teamName': 'North',
        'reason': 'Incorrect score',
        'proposedHomeScore': 2,
        'proposedAwayScore': 1,
        'createdAt': '2026-12-01T10:30:00',
        'eventName': 'Cup',
        'homeTeamName': 'North',
        'awayTeamName': 'South',
        'homeScore': 1,
        'awayScore': 1,
      });

      expect(dispute.status, AdminDisputeStatus.open);
      expect(dispute.currentScore, '1–1');
      expect(dispute.proposedScore, '2–1');
      expect(dispute.createdAt, DateTime(2026, 12, 1, 10, 30));
    },
  );

  test('sends only an accepted decision and the corrected fields provided', () {
    const request = ResolveAdminDisputeRequest(
      accepted: true,
      homeScore: 2,
      awayScore: 1,
    );

    expect(request.toJson(), {
      'accepted': true,
      'note': null,
      'homeScore': 2,
      'awayScore': 1,
    });
  });
}
