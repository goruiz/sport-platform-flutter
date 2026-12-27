import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/di/service_locator.dart';
import 'package:de_rebote/modules/players/presentation/pages/invitations_page.dart';
import 'package:de_rebote/modules/players/presentation/providers/invitations_notifier.dart';
import 'package:de_rebote/shared/widgets/hero_icon_button.dart';

/// La campana de la cabecera: abre la bandeja de invitaciones y avisa cuántas hay pendientes.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final notifier = getIt<InvitationsNotifier>();
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) => HeroIconButton(
        icon: Icons.notifications_none,
        semanticLabel: LocaleKeys.invitations_title.tr(),
        badgeCount: notifier.pendingCount,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InvitationsPage())),
      ),
    );
  }
}
