import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/events/domain/event_browse_models.dart';
import 'package:sport_platform/modules/admin/events/domain/event_browse_rules.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// Una opción de un paso de la pantalla de eventos (una organización, el propietario o un tipo de evento): su nombre, qué es
/// y cuántos eventos tiene, cuántos corren y cuántos resultados esperan.
class EventGroupCard extends StatelessWidget {
  static const double _iconTileSize = 44;

  final EventGroup group;
  final IconData icon;
  final VoidCallback onTap;

  const EventGroupCard({super.key, required this.group, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final subtitleKey = group.subtitleKey;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: _iconTileSize,
            height: _iconTileSize,
            decoration: BoxDecoration(color: palette.actionSoft, borderRadius: BorderRadius.circular(AppRadius.compact)),
            child: Icon(icon, color: palette.actionInk),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(getGroupLabel(group, (key) => key.tr()), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                if (subtitleKey != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.hairline),
                    child: Text(subtitleKey.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _Figure(text: LocaleKeys.admin_events_browse_figures_events.tr(namedArgs: {'count': '${group.eventCount}'})),
                    if (group.activeCount > 0) _Figure(text: LocaleKeys.admin_events_browse_figures_active.tr(namedArgs: {'count': '${group.activeCount}'})),
                    if (group.awaitingResultCount > 0)
                      _Figure(
                        text: LocaleKeys.admin_events_browse_figures_awaiting.tr(namedArgs: {'count': '${group.awaitingResultCount}'}),
                        color: palette.warnInk,
                      ),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: palette.ink3),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final String text;
  final Color? color;

  const _Figure({required this.text, this.color});

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.caption.copyWith(color: color ?? context.palette.ink2, fontWeight: FontWeight.w600));
}
