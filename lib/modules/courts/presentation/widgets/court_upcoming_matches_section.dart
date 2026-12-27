import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/modules/matches/data/models/match_model.dart';
import 'package:de_rebote/modules/matches/presentation/widgets/match_row.dart';
import 'package:de_rebote/shared/enums/summary_status.dart';
import 'package:de_rebote/shared/widgets/app_card.dart';
import 'package:de_rebote/shared/widgets/skeleton_box.dart';
import 'package:de_rebote/core/theme/app_palette.dart';

/// Los partidos que vienen en una cancha. Solo dibuja y avisa: la lectura la hace quien la use.
class CourtUpcomingMatchesSection extends StatelessWidget {
  final SummaryStatus status;
  final List<MatchModel> matches;
  final ValueChanged<MatchModel> onMatchTap;
  final VoidCallback onRetry;

  const CourtUpcomingMatchesSection({
    super.key,
    required this.status,
    required this.matches,
    required this.onMatchTap,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    return switch (status) {
      SummaryStatus.loading => const SkeletonBox(height: 110),
      SummaryStatus.failed => _buildMessage(context, LocaleKeys.mobile_courts_upcoming_error.tr(), withRetry: true),
      SummaryStatus.ready when matches.isEmpty => _buildMessage(context, LocaleKeys.mobile_courts_upcoming_empty.tr()),
      SummaryStatus.ready => Column(
          children: [
            for (final match in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: MatchRow(
                  match: match,
                  homeName: match.homeTeamName ?? '—',
                  awayName: match.awayTeamName ?? '—',
                  onTap: () => onMatchTap(match),
                ),
              ),
          ],
        ),
    };
  }

  Widget _buildMessage(BuildContext context, String message, {bool withRetry = false}) => AppCard(
        child: Row(
          children: [
            Expanded(child: Text(message, style: AppTextStyles.bodyMuted.copyWith(color: context.palette.ink2))),
            if (withRetry)
              TextButton(onPressed: onRetry, child: Text(LocaleKeys.common_retry.tr())),
          ],
        ),
      );
}
