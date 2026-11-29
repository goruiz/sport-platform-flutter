import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/courts/data/models/court_model.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// Un complejo con sus canchas dentro, de un vistazo: el encabezado dice cuál es y dónde queda (y, si se toca, abre el
/// complejo con su mapa) y debajo va cada cancha, que se toca para abrirla. Sin [onTapHeader] el encabezado solo rotula (es
/// el caso de las canchas que no son de ningún complejo).
class ComplexSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;

  /// La dirección o referencia del complejo.
  final String? location;

  /// Un aviso bajo la dirección (por ejemplo, que el complejo no tiene ubicación en el mapa).
  final String? note;
  final VoidCallback? onTapHeader;
  final List<CourtModel> courts;
  final ValueChanged<CourtModel> onTapCourt;

  const ComplexSectionCard({
    super.key,
    required this.icon,
    required this.title,
    this.location,
    this.note,
    this.onTapHeader,
    required this.courts,
    required this.onTapCourt,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.tight),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          Divider(height: 1, color: context.palette.line),
          if (courts.isEmpty) _buildNoCourts(context) else for (final court in courts) _CourtRow(court: court, onTap: () => onTapCourt(court)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return InkWell(
      onTap: onTapHeader,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: context.palette.actionInk, size: 26),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.cardTitle.copyWith(fontSize: 16)),
                  if (location?.isNotEmpty ?? false) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(location!, style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    LocaleKeys.mobile_complexes_courts_count.tr(namedArgs: {'count': '${courts.length}'}),
                    style: AppTextStyles.caption.copyWith(color: context.palette.actionInk),
                  ),
                  if (note?.isNotEmpty ?? false) ...[
                    const SizedBox(height: AppSpacing.hairline),
                    Text(note!, style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
                  ],
                ],
              ),
            ),
            if (onTapHeader != null) Icon(Icons.chevron_right, color: context.palette.ink3),
          ],
        ),
      ),
    );
  }

  Widget _buildNoCourts(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Text(LocaleKeys.mobile_complexes_no_courts.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
    );
  }
}

/// Una cancha dentro de la tarjeta de su complejo.
class _CourtRow extends StatelessWidget {
  final CourtModel court;
  final VoidCallback onTap;

  const _CourtRow({required this.court, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.sports_soccer, color: context.palette.actionInk, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(court.name, style: AppTextStyles.body.copyWith(color: context.palette.ink)),
                  if (court.description?.isNotEmpty ?? false)
                    Text(court.description!, style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: context.palette.ink3),
          ],
        ),
      ),
    );
  }
}
