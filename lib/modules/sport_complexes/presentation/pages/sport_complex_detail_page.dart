import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/utils/external_links.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/services/external_launcher.dart';
import 'package:sport_platform/modules/courts/data/models/court_model.dart';
import 'package:sport_platform/modules/courts/presentation/pages/court_detail_page.dart';
import 'package:sport_platform/modules/courts/presentation/widgets/court_day_card.dart';
import 'package:sport_platform/modules/sport_complexes/domain/complex_overview.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/location_map.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';
import 'package:sport_platform/shared/widgets/section_header.dart';

/// Un complejo: primero el mapa (dónde queda), luego su dirección y, debajo, cada cancha con cómo está hoy. Tocar una cancha
/// abre su agenda por días.
class SportComplexDetailPage extends StatelessWidget {
  static const double _mapCardPadding = AppSpacing.md;

  final ComplexOverview overview;

  const SportComplexDetailPage({super.key, required this.overview});

  /// La agenda de una cancha del complejo (sin el enlace de vuelta al complejo: ya se viene de él).
  void _openCourt(BuildContext context, CourtModel court) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CourtDetailPage(court: court)));
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final complex = overview.complex;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(title: complex.name, onBack: () => Navigator.of(context).maybePop()),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.listBottom),
              children: [
                if (complex.hasMapPosition) ...[
                  AppCard(
                    padding: const EdgeInsets.all(_mapCardPadding),
                    child: LocationMap(latitude: complex.latitude!, longitude: complex.longitude!),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _DirectionsButton(latitude: complex.latitude!, longitude: complex.longitude!),
                ] else
                  AppCard(child: Text(LocaleKeys.mobile_complexes_no_location_detail.tr(), style: AppTextStyles.body.copyWith(color: context.palette.ink2))),
                if (_hasAbout(complex.location, complex.description)) ...[const SizedBox(height: AppSpacing.md), _buildAbout(context)],
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(title: LocaleKeys.mobile_complexes_courts_title.tr()),
                const SizedBox(height: AppSpacing.sm),
                if (overview.courts.isEmpty)
                  Text(LocaleKeys.mobile_complexes_no_courts.tr(), style: AppTextStyles.secondary.copyWith(color: context.palette.ink2))
                else ...[
                  for (final court in overview.courts) CourtDayCard(court: court, onTap: () => _openCourt(context, court)),
                  Text(LocaleKeys.mobile_courts_day_bar_legend.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _hasAbout(String? location, String? description) => (location?.isNotEmpty ?? false) || (description?.isNotEmpty ?? false);

  /// La dirección y la descripción del complejo.
  Widget _buildAbout(BuildContext context) {
    final complex = overview.complex;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (complex.location?.isNotEmpty ?? false) _AboutLine(icon: Icons.place_outlined, text: complex.location!),
          if (complex.description?.isNotEmpty ?? false) _AboutLine(icon: Icons.info_outline, text: complex.description!),
        ],
      ),
    );
  }
}

/// Abre la ruta hasta el complejo en la aplicación de mapas del dispositivo.
class _DirectionsButton extends StatelessWidget {
  final double latitude;
  final double longitude;

  const _DirectionsButton({required this.latitude, required this.longitude});

  Future<void> _open(BuildContext context) async {
    final opened = await ExternalLauncher.open(ExternalLinks.directionsTo(latitude: latitude, longitude: longitude));
    if (!opened && context.mounted) AppSnackbar.error(context, LocaleKeys.mobile_complexes_directions_error.tr());
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => _open(context),
      icon: const Icon(Icons.directions_outlined),
      label: Text(LocaleKeys.mobile_complexes_directions.tr()),
    );
  }
}

class _AboutLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _AboutLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: palette.actionInk),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: AppTextStyles.body.copyWith(color: palette.ink))),
        ],
      ),
    );
  }
}
