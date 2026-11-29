import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/matches/presentation/providers/match_venue_notifier.dart';
import 'package:sport_platform/shared/widgets/location_map.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// «El lugar»: el mapa del complejo, su nombre con la cancha y el horario de la cancha ese día. Lo que no se pudo leer (el
/// mapa de un complejo sin ubicación, el horario) simplemente no sale.
class MatchVenueCard extends StatelessWidget {
  final MatchVenue venue;

  const MatchVenueCard({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final details = [
      if (venue.hasOpeningHours) LocaleKeys.match_detail_venue_open_hours.tr(namedArgs: {'opens': venue.opensAt!, 'closes': venue.closesAt!}),
      if (venue.address != null && venue.address!.isNotEmpty) venue.address!,
    ].join(' · ');
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: palette.actionInk, size: 20),
              const SizedBox(width: AppSpacing.snug),
              Expanded(child: Text(LocaleKeys.match_detail_venue_title.tr(), style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: 17))),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (venue.hasMapPosition) ...[
            LocationMap(latitude: venue.latitude!, longitude: venue.longitude!),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(venue.title, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: 16)),
          if (details.isNotEmpty) Text(details, style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
        ],
      ),
    );
  }
}
