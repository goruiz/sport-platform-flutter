import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/shared/widgets/brand_header.dart';
import 'package:sport_platform/shared/widgets/hero_icon_button.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// La cabecera verde del detalle de un torneo: volver, su nombre y, en pastillas, su estado, su formato y sus fechas.
/// Las pestañas van debajo, así que la cabecera es la compacta.
class LeagueHeader extends StatelessWidget {
  static const double _nameSize = 26;

  final EventModel event;

  const LeagueHeader({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final dates = DateFormatters.shortRange(event.startDate, event.endDate, context.locale.languageCode);
    return BrandHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HeroIconButton(
                icon: Icons.chevron_left,
                semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Text(
                  LocaleKeys.leagues_hero_title.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.secondary.copyWith(color: palette.onHero2, fontWeight: FontWeight.w600),
                ),
              ),
              // Del mismo ancho que el botón de volver, para que el título quede en el centro.
              const SizedBox(width: HeroIconButton.size),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(event.name, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppTextStyles.pageTitle.copyWith(color: palette.onHero, fontSize: _nameSize)),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              StatusPill.forEvent(event.status, onHero: true),
              if (event.format.isNotEmpty) StatusPill(label: event.format, tone: StatusTone.mute, onHero: true),
              StatusPill(label: dates, tone: StatusTone.mute, onHero: true),
            ],
          ),
        ],
      ),
    );
  }
}
