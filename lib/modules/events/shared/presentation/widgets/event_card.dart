import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/event_progress.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/progress_bar.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Un torneo en una lista: su icono, su nombre, su formato y fechas, en qué estado está y cuánto del torneo ya pasó.
class EventCard extends StatelessWidget {
  static const double _iconTile = 44;
  static const double _iconTileRadius = 15;

  /// Cuánto se apaga la tarjeta de un evento que por ahora no se puede ver.
  static const double _unavailableOpacity = 0.55;

  final EventModel event;
  final IconData typeIcon;
  final VoidCallback? onTap;

  /// El reloj, solo para el avance; por defecto el del sistema.
  final DateTime? now;

  const EventCard({super.key, required this.event, this.typeIcon = Icons.emoji_events_outlined, this.onTap, this.now});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final clock = now ?? DateTime.now();
    final dates = DateFormatters.shortRange(event.startDate, event.endDate, context.locale.languageCode);
    final subtitle = event.format.isEmpty ? dates : '${event.format} · $dates';
    final card = AppCard(
      onTap: onTap,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: _iconTile,
                height: _iconTile,
                decoration: BoxDecoration(color: palette.actionSoft, borderRadius: BorderRadius.circular(_iconTileRadius)),
                child: Icon(typeIcon, color: palette.actionInk),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: 16.5, height: 1.2),
                    ),
                    Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (event.isUnavailable)
                StatusPill(label: LocaleKeys.event_unavailable_badge.tr(), tone: StatusTone.mute)
              else
                StatusPill.forEvent(event.status),
            ],
          ),
          ..._buildProgress(context, clock),
        ],
      ),
    );
    return event.isUnavailable ? Opacity(opacity: _unavailableOpacity, child: card) : card;
  }

  /// Lo que dice del avance: la barra y su porcentaje si está en curso; si no, cuándo empieza o cuándo terminó (una barra
  /// vacía o llena no cuenta nada que el estado no diga ya).
  List<Widget> _buildProgress(BuildContext context, DateTime clock) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    final progress = eventProgress(event, clock);
    final caption = isEventInProgress(event, clock)
        ? LocaleKeys.home_in_progress_percent.tr(namedArgs: {'percent': '${(progress * 100).round()}'})
        : progress == 0
            ? LocaleKeys.mobile_events_starts_on.tr(namedArgs: {'date': DateFormat.yMMMd(languageCode).format(event.startDate)})
            : LocaleKeys.mobile_events_ended_on.tr(namedArgs: {'date': DateFormat.yMMMd(languageCode).format(event.endDate)});
    return [
      const SizedBox(height: AppSpacing.md),
      if (isEventInProgress(event, clock)) ...[
        ProgressBar(value: progress, semanticLabel: caption),
        const SizedBox(height: AppSpacing.sm),
      ],
      Text(caption, style: AppTextStyles.secondary.copyWith(color: palette.ink2, fontWeight: FontWeight.w500)),
    ];
  }
}
