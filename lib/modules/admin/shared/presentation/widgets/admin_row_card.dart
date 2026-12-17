import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// Una acción del menú «⋮» de una fila (editar, eliminar, ver equipos…).
class AdminRowAction {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Una acción que destruye algo se dibuja en rojo.
  final bool isDestructive;

  /// Una acción que ahora no se puede hacer (por ejemplo, editar algo bloqueado por el plan) se ve apagada y no responde.
  final bool isEnabled;

  const AdminRowAction({required this.icon, required this.label, required this.onTap, this.isDestructive = false, this.isEnabled = true});
}

/// La fila estándar de una lista de gestión: un título, líneas de apoyo, insignias (estados, tipos) y el menú «⋮» con las
/// acciones del registro. Tocar la fila hace [onTap] (normalmente abrir el detalle o editar).
class AdminRowCard extends StatelessWidget {
  final String title;
  final List<String> details;
  final List<Widget> badges;
  final List<AdminRowAction> actions;
  final VoidCallback? onTap;
  final Widget? leading;

  const AdminRowCard({super.key, required this.title, this.details = const [], this.badges = const [], this.actions = const [], this.onTap, this.leading});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.md)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                for (final detail in details)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.hairline),
                    child: Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
                  ),
                if (badges.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: badges),
                  ),
              ],
            ),
          ),
          if (actions.isNotEmpty) _ActionsMenu(actions: actions),
        ],
      ),
    );
  }
}

class _ActionsMenu extends StatelessWidget {
  final List<AdminRowAction> actions;

  const _ActionsMenu({required this.actions});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PopupMenuButton<AdminRowAction>(
      onSelected: (action) => action.onTap(),
      itemBuilder: (_) => [
        for (final action in actions)
          PopupMenuItem(
            value: action,
            enabled: action.isEnabled,
            child: Row(
              children: [
                Icon(action.icon, size: 20, color: action.isDestructive ? palette.liveInk : palette.ink2),
                const SizedBox(width: AppSpacing.md),
                Text(action.label, style: TextStyle(color: action.isDestructive ? palette.liveInk : null)),
              ],
            ),
          ),
      ],
    );
  }
}
