import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/courts/data/models/court_availability_model.dart';
import 'package:sport_platform/modules/courts/domain/court_agenda.dart';
import 'package:sport_platform/shared/enums/summary_status.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// Los horarios de una cancha en el día elegido: los días para escoger y, debajo, qué tramos están libres y cuáles
/// ocupa un partido. Solo dibuja y avisa: la lectura la hace quien la use.
class CourtScheduleSection extends StatelessWidget {
  final List<DateTime> days;
  final DateTime selectedDay;
  final SummaryStatus status;
  final CourtAvailabilityModel? availability;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onRetry;

  const CourtScheduleSection({
    super.key,
    required this.days,
    required this.selectedDay,
    required this.status,
    required this.availability,
    required this.onDaySelected,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDayChips(context),
        const SizedBox(height: AppSpacing.md),
        _buildBody(context),
      ],
    );
  }

  Widget _buildDayChips(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, index) {
          final day = days[index];
          return ChoiceChip(
            label: Text(DateFormatters.friendlyDay(day, languageCode)),
            selected: day == selectedDay,
            onSelected: (_) => onDaySelected(day),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final loaded = availability;
    if (status == SummaryStatus.loading) return const SkeletonBox(height: 120);
    if (status == SummaryStatus.failed || loaded == null) return _buildError(context);
    final timeline = buildDayTimeline(loaded);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          LocaleKeys.mobile_courts_opening_hours.tr(args: [loaded.opensAt, loaded.closesAt]),
          style: AppTextStyles.caption.copyWith(color: context.palette.ink3),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final entry in timeline) _TimelineRow(entry: entry),
        const SizedBox(height: AppSpacing.xs),
        Text(LocaleKeys.mobile_courts_schedule_note.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
      ],
    );
  }

  Widget _buildError(BuildContext context) => AppCard(
        child: Row(
          children: [
            Expanded(
              child: Text(LocaleKeys.mobile_courts_schedule_error.tr(), style: AppTextStyles.bodyMuted.copyWith(color: context.palette.ink2)),
            ),
            TextButton(onPressed: onRetry, child: Text(LocaleKeys.common_retry.tr())),
          ],
        ),
      );
}

class _TimelineRow extends StatelessWidget {
  final DayTimelineEntry entry;

  const _TimelineRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isFree = entry.kind == DayTimelineKind.free;
    return AppCard(
      accent: isFree ? context.palette.ok : context.palette.warn,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          Icon(
            isFree ? Icons.check_circle_outline : Icons.event_busy_outlined,
            size: 20,
            color: isFree ? context.palette.actionInk : context.palette.warnInk,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${DateFormatters.time(entry.startsAt)} – ${DateFormatters.time(entry.endsAt)}',
                  style: AppTextStyles.cardTitle,
                ),
                Text(_subtitle(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _subtitle() {
    if (entry.kind == DayTimelineKind.free) {
      return '${LocaleKeys.mobile_courts_slot_free.tr()} · ${formatSlotDuration(entry.duration)}';
    }
    return entry.matchTitle ?? LocaleKeys.mobile_courts_slot_busy.tr();
  }
}
