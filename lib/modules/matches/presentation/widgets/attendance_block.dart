import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/matches/data/models/match_attendance_model.dart';
import 'package:sport_platform/modules/matches/domain/match_attendance_rules.dart';

/// «¿Vas al partido?»: los botones «Voy / No voy» y, una vez respondido, la confirmación con cuántos de su equipo van y «Cambiar».
/// Lo usan el Inicio (dentro de la entrada del próximo partido) y el detalle del partido, con el estado de
/// `MatchAttendanceNotifier`. Solo dibuja y avisa: quien lo usa lee y guarda la asistencia.
class AttendanceBlock extends StatelessWidget {
  static const double _doneIconSize = 20;

  final MatchAttendanceModel attendance;

  /// El equipo del jugador: de él se cuenta quién va. Los del rival no se listan.
  final String? myTeamId;

  /// Todavía se puede responder o cambiar la respuesta; si no, solo se ve lo que ya se respondió.
  final bool canAnswer;
  final bool isSaving;
  final ValueChanged<AttendanceStatus> onAnswer;
  final VoidCallback onClearAnswer;

  const AttendanceBlock({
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
    final answer = attendance.myStatus;
    if (answer == null) {
      return canAnswer ? _buildQuestion(context) : _buildClosedNote(context);
    }
    return _buildAnswered(context, answer);
  }

  Widget _buildQuestion(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          LocaleKeys.attendance_block_question.tr(),
          style: AppTextStyles.sectionTitle.copyWith(color: context.palette.ink, fontSize: 17),
        ),
        const SizedBox(height: AppSpacing.snug),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: isSaving ? null : () => onAnswer(AttendanceStatus.confirmed),
                icon: const Icon(Icons.check, size: _doneIconSize),
                label: Text(LocaleKeys.match_detail_attendance_confirm.tr()),
              ),
            ),
            const SizedBox(width: AppSpacing.snug),
            Expanded(
              child: OutlinedButton(
                onPressed: isSaving ? null : () => onAnswer(AttendanceStatus.declined),
                child: Text(LocaleKeys.attendance_block_no.tr()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Cuando ya no se puede responder y no hubo respuesta: por qué no hay botones.
  Widget _buildClosedNote(BuildContext context) {
    return Text(
      LocaleKeys.match_detail_attendance_closed.tr(),
      style: AppTextStyles.body.copyWith(color: context.palette.ink2),
    );
  }

  Widget _buildAnswered(BuildContext context, AttendanceStatus answer) {
    final palette = context.palette;
    final isConfirmed = answer == AttendanceStatus.confirmed;
    final tone = isConfirmed ? StatusTone.ok : StatusTone.mute;
    final ink = palette.inkOf(tone);
    final goingCount = splitTeamAttendance(attendance.attendees, myTeamId).confirmed.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
      decoration: BoxDecoration(color: palette.softOf(tone), borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(
        children: [
          Icon(isConfirmed ? Icons.check : Icons.close, size: _doneIconSize, color: ink),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.snug),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (isConfirmed ? LocaleKeys.attendance_block_confirmed_title : LocaleKeys.attendance_block_declined_title).tr(),
                    style: AppTextStyles.body.copyWith(color: ink, fontWeight: FontWeight.w600),
                  ),
                  if (isConfirmed && goingCount > 0)
                    Text(
                      LocaleKeys.attendance_block_team_going.tr(namedArgs: {'count': '$goingCount'}),
                      style: AppTextStyles.caption.copyWith(color: ink),
                    ),
                ],
              ),
            ),
          ),
          if (canAnswer)
            TextButton(
              onPressed: isSaving ? null : onClearAnswer,
              child: Text(LocaleKeys.attendance_block_change.tr()),
            ),
        ],
      ),
    );
  }
}
