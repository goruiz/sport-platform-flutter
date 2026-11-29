import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';
import 'package:sport_platform/modules/users/presentation/providers/profile_summary_notifier.dart';
import 'package:sport_platform/modules/users/presentation/widgets/profile_section.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

/// «Tus números» en el perfil: partidos jugados, goles, asistencias y tarjetas amarillas, sumados en todos los eventos del
/// jugador. Cada estado dice qué pasa: cargando, falló (con reintentar) o aún sin nada registrado.
class ProfileStatsSection extends StatelessWidget {
  static const double _skeletonHeight = 84;
  static const double _valueSize = 24;

  final SummaryStatus status;
  final PlayerStatsModel? stats;
  final VoidCallback onRetry;

  const ProfileStatsSection({super.key, required this.status, required this.stats, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final totals = stats;
    return switch (status) {
      SummaryStatus.loading => const SkeletonBox(height: _skeletonHeight, radius: AppRadius.lg),
      SummaryStatus.failed => _buildMessage(LocaleKeys.mobile_profile_stats_error.tr(), onRetry: onRetry),
      SummaryStatus.ready when totals == null => _buildMessage(LocaleKeys.mobile_profile_stats_empty.tr()),
      SummaryStatus.ready => _buildTiles(context, totals!),
    };
  }

  Widget _buildMessage(String message, {VoidCallback? onRetry}) {
    return ProfileSection(title: LocaleKeys.mobile_profile_section_numbers.tr(), children: [ProfileMessageRow(message: message, onRetry: onRetry)]);
  }

  Widget _buildTiles(BuildContext context, PlayerStatsModel totals) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
          child: Semantics(header: true, child: Text(LocaleKeys.mobile_profile_section_numbers.tr().toUpperCase(), style: AppTextStyles.overline.copyWith(color: context.palette.ink3))),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Tile(value: totals.matchesPlayed, label: LocaleKeys.rankings_my_stats_matches.tr()),
              const SizedBox(width: AppSpacing.sm),
              _Tile(value: totals.goals, label: LocaleKeys.rankings_my_stats_goals.tr()),
              const SizedBox(width: AppSpacing.sm),
              _Tile(value: totals.assists, label: LocaleKeys.rankings_my_stats_assists.tr()),
              const SizedBox(width: AppSpacing.sm),
              _Tile(value: totals.yellowCards, label: LocaleKeys.rankings_my_stats_yellow.tr()),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final int value;
  final String label;

  const _Tile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.md),
        child: Column(
          children: [
            Text('$value', style: AppTextStyles.sectionTitle.copyWith(color: palette.ink, fontSize: ProfileStatsSection._valueSize, fontWeight: FontWeight.w700)),
            Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.ink3, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
