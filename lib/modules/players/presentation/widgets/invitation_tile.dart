import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/core/utils/date_formatters.dart';
import 'package:de_rebote/modules/players/data/models/team_invitation_model.dart';
import 'package:de_rebote/shared/widgets/app_card.dart';
import 'package:de_rebote/shared/widgets/initials_avatar.dart';
import 'package:de_rebote/core/theme/app_palette.dart';

/// Una invitación a un equipo con sus dos respuestas: aceptar o rechazar.
class InvitationTile extends StatelessWidget {
  final TeamInvitationModel invitation;

  /// Mientras se responde, los botones quedan deshabilitados para no mandar la respuesta dos veces.
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const InvitationTile({
    super.key,
    required this.invitation,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final expiresAt = invitation.expiresAt;
    final teamName = invitation.teamName ?? LocaleKeys.invitations_unknown_team.tr();
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(name: teamName, size: 46),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(teamName, style: AppTextStyles.cardTitle.copyWith(fontSize: 16)),
                    const SizedBox(height: AppSpacing.hairline),
                    Text(LocaleKeys.invitations_invited_you.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
                  ],
                ),
              ),
            ],
          ),
          if (expiresAt != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.schedule, size: 15, color: context.palette.ink3),
                const SizedBox(width: AppSpacing.tight),
                Text(
                  LocaleKeys.invitations_expires.tr(args: [DateFormatters.date(expiresAt)]),
                  style: AppTextStyles.caption.copyWith(color: context.palette.ink3),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : onDecline,
                  child: Text(LocaleKeys.invitations_decline.tr()),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton(
                  onPressed: busy ? null : onAccept,
                  child: busy
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: context.palette.onAction),
                        )
                      : Text(LocaleKeys.invitations_accept.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
