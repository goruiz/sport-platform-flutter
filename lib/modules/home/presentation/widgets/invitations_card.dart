import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/players/presentation/pages/invitations_page.dart';
import 'package:sport_platform/modules/players/presentation/providers/invitations_notifier.dart';

/// La tira ámbar de las invitaciones a equipos que esperan respuesta: cuántas hay y de qué equipos, con un toque para abrir
/// la bandeja. No se dibuja nada si no hay ninguna: sin invitaciones no hay nada que decidir.
class InvitationsCard extends StatelessWidget {
  const InvitationsCard({super.key});

  /// «Tienes 1 invitación pendiente» / «Tienes 3 invitaciones pendientes»: el singular tiene su propio texto.
  static String _title(int count) => count == 1
      ? LocaleKeys.invitations_pending_count_one.tr()
      : LocaleKeys.invitations_pending_count.tr(namedArgs: {'count': '$count'});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final notifier = getIt<InvitationsNotifier>();
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        if (notifier.pendingCount == 0) return const SizedBox.shrink();
        final teamNames = notifier.invitations.map((invitation) => invitation.teamName).whereType<String>().join(', ');
        final radius = BorderRadius.circular(AppRadius.option);
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
          child: Material(
            color: palette.warnSoft,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InvitationsPage())),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.control, vertical: AppSpacing.md),
                child: Row(
                  children: [
                    Icon(Icons.mail_outline, color: palette.warnInk, size: 20),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_title(notifier.pendingCount), style: AppTextStyles.body.copyWith(color: palette.warnInk, fontWeight: FontWeight.w600)),
                          Text(
                            teamNames.isEmpty ? LocaleKeys.home_invitation_strip_hint.tr() : teamNames,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(color: palette.warnInk),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: palette.warnInk, size: 18),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
