import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/event_progress.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/progress_bar.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// El torneo del jugador que está en curso (o el próximo): su nombre, sus fechas, su estado y cuánto del torneo ya pasó.
class EventInProgressCard extends StatelessWidget {
  static const double _iconTile = 44;
  static const double _iconTileRadius = 15;

  final EventModel event;
  final DateTime? now;
  final VoidCallback onTap;

  const EventInProgressCard({super.key, required this.event, required this.onTap, this.now});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final progress = eventProgress(event, now ?? DateTime.now());
    final percent = (progress * 100).round();
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: _iconTile,
                height: _iconTile,
                decoration: BoxDecoration(color: palette.actionSoft, borderRadius: BorderRadius.circular(_iconTileRadius)),
                child: Icon(Icons.emoji_events_outlined, color: palette.actionInk),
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
                    Text(
                      DateFormatters.shortRange(event.startDate, event.endDate, context.locale.languageCode),
                      style: AppTextStyles.caption.copyWith(color: palette.ink3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusPill.forEvent(event.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ProgressBar(value: progress, semanticLabel: LocaleKeys.home_in_progress_percent.tr(namedArgs: {'percent': '$percent'})),
          const SizedBox(height: AppSpacing.sm),
          Text(
            LocaleKeys.home_in_progress_percent.tr(namedArgs: {'percent': '$percent'}),
            style: AppTextStyles.secondary.copyWith(color: palette.ink2, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
