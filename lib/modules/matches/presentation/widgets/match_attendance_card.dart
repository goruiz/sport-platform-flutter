import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/matches/data/models/match_attendance_model.dart';
import 'package:sport_platform/modules/matches/domain/match_attendance_rules.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/attendance_block.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/initials_avatar.dart';

/// La tarjeta «Asistencia» del detalle de un partido: el bloque «¿Vas al partido?» y, debajo, quiénes de su equipo van y quiénes
/// no. Solo dibuja y avisa: quien la usa lee y guarda la asistencia.
class MatchAttendanceCard extends StatelessWidget {
  final MatchAttendanceModel attendance;

  /// El equipo del jugador: de él se muestra quién va. Los del rival no se listan.
  final String? myTeamId;

  /// Todavía se puede responder; si no, solo se ve lo que ya se respondió.
  final bool canAnswer;
  final bool isSaving;
  final ValueChanged<AttendanceStatus> onAnswer;
  final VoidCallback onClearAnswer;

  const MatchAttendanceCard({
    super.key,
    required this.attendance,
    required this.myTeamId,
    required this.canAnswer,
    required this.isSaving,
    required this.onAnswer,
    required this.onClearAnswer,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final team = splitTeamAttendance(attendance.attendees, myTeamId);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.event_available_outlined, color: palette.actionInk, size: 20),
              const SizedBox(width: AppSpacing.snug),
              Expanded(child: Text(LocaleKeys.match_detail_attendance_card_title.tr(), style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: 17))),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AttendanceBlock(
            attendance: attendance,
            myTeamId: myTeamId,
            canAnswer: canAnswer,
            isSaving: isSaving,
            onAnswer: onAnswer,
            onClearAnswer: onClearAnswer,
          ),
          if (team.hasAnswers) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              LocaleKeys.match_detail_attendance_summary.tr(namedArgs: {'confirmed': '${team.confirmed.length}', 'declined': '${team.declined.length}'}),
              style: AppTextStyles.caption.copyWith(color: palette.ink3, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final attendee in team.confirmed) _AttendeeChip(attendee: attendee, isGoing: true),
                for (final attendee in team.declined) _AttendeeChip(attendee: attendee, isGoing: false),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Un jugador que respondió: su inicial en un círculo y su nombre, en verde suave si va y en gris si no.
class _AttendeeChip extends StatelessWidget {
  static const double _height = 34;
  static const double _avatarSize = 26;

  final MatchAttendee attendee;
  final bool isGoing;

  const _AttendeeChip({required this.attendee, required this.isGoing});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = attendee.playerName ?? LocaleKeys.match_detail_unknown_player.tr();
    return Container(
      height: _height,
      padding: const EdgeInsets.only(left: AppSpacing.xs, right: AppSpacing.md),
      decoration: BoxDecoration(
        color: isGoing ? palette.actionSoft : palette.muteSoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InitialsAvatar(name: name, size: _avatarSize),
          const SizedBox(width: AppSpacing.sm),
          Text(name, style: AppTextStyles.secondary.copyWith(color: isGoing ? palette.actionInk : palette.muteInk, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
