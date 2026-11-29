import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/courts/data/datasource/court_availability_service.dart';
import 'package:sport_platform/modules/courts/data/models/court_availability_model.dart';
import 'package:sport_platform/modules/courts/data/models/court_model.dart';
import 'package:sport_platform/modules/courts/domain/court_agenda.dart';
import 'package:sport_platform/modules/courts/domain/court_day_bar.dart';
import 'package:sport_platform/modules/courts/presentation/widgets/court_day_bar.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Una cancha con cómo está hoy: su nombre, cuántos partidos tiene, la barra del día y, debajo, de qué hora a qué hora y
/// entre quiénes es cada partido. La disponibilidad se lee al abrirse; si falla, la cancha se ve igual, sin barra. Tocarla
/// abre su agenda por días.
class CourtDayCard extends StatefulWidget {
  static const double _skeletonHeight = 56;

  final CourtModel court;
  final VoidCallback onTap;

  /// El día que se muestra; por defecto, hoy.
  final DateTime? day;

  const CourtDayCard({super.key, required this.court, required this.onTap, this.day});

  @override
  State<CourtDayCard> createState() => _CourtDayCardState();
}

class _CourtDayCardState extends State<CourtDayCard> {
  late final Future<CourtAvailabilityModel?> _availability = _read();

  /// Una lectura que falla deja la tarjeta sin barra en vez de romper la pantalla del complejo.
  Future<CourtAvailabilityModel?> _read() async {
    try {
      return await getIt<CourtAvailabilityService>().getByDay(widget.court.id, widget.day ?? DateTime.now());
    } catch (error) {
      AppLogger.warning('_CourtDayCardState._read', error);
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AppCard(
      onTap: widget.onTap,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: FutureBuilder<CourtAvailabilityModel?>(
        future: _availability,
        builder: (context, snapshot) {
          final loaded = snapshot.data;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(loaded),
              if (snapshot.connectionState == ConnectionState.waiting) ...[
                const SizedBox(height: AppSpacing.md),
                const SkeletonBox(height: CourtDayCard._skeletonHeight, radius: AppRadius.compact),
              ] else if (loaded != null) ..._buildDay(loaded),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(CourtAvailabilityModel? availability) {
    final palette = context.palette;
    return Row(
      children: [
        Icon(Icons.sports_soccer, color: palette.actionInk),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.court.name, style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
              if (widget.court.description?.isNotEmpty ?? false)
                Text(widget.court.description!, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
            ],
          ),
        ),
        if (availability != null)
          StatusPill(label: LocaleKeys.mobile_courts_busy_count.tr(namedArgs: {'count': '${availability.busySlots.length}'}), tone: StatusTone.mute),
        const SizedBox(width: AppSpacing.xs),
        Icon(Icons.chevron_right, color: palette.ink3),
      ],
    );
  }

  List<Widget> _buildDay(CourtAvailabilityModel availability) {
    final palette = context.palette;
    final segments = buildDayBarSegments(availability);
    return [
      const SizedBox(height: AppSpacing.md),
      if (segments.isNotEmpty || availability.freeSlots.isNotEmpty)
        CourtDayBar(
          segments: segments,
          scaleHours: buildDayBarScaleHours(availability.opensAt, availability.closesAt),
          semanticLabel: LocaleKeys.mobile_courts_day_bar_label.tr(namedArgs: {'court': widget.court.name}),
        ),
      for (final slot in availability.busySlots) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${DateFormatters.time(slot.startsAt)}–${DateFormatters.time(slot.endsAt)} · ${describeBusyMatch(slot) ?? LocaleKeys.mobile_courts_slot_busy.tr()}',
          style: AppTextStyles.secondary.copyWith(color: palette.ink2),
        ),
      ],
    ];
  }
}
