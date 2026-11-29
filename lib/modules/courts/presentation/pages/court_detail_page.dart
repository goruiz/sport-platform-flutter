import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/courts/presentation/providers/court_detail_notifier.dart';
import 'package:sport_platform/modules/courts/presentation/widgets/court_schedule_section.dart';
import 'package:sport_platform/modules/courts/presentation/widgets/court_upcoming_matches_section.dart';
import 'package:sport_platform/modules/courts/data/models/court_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/presentation/pages/match_detail_page.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';

/// Una cancha: dónde está, qué horarios tiene libres cada día y qué partidos se juegan en ella.
///
/// [onOpenComplex] lleva al complejo de la cancha, con su mapa; si es null no se ofrece el enlace (por ejemplo, cuando
/// se llegó a la cancha desde el propio complejo).
class CourtDetailPage extends StatefulWidget {
  final CourtModel court;
  final VoidCallback? onOpenComplex;

  const CourtDetailPage({super.key, required this.court, this.onOpenComplex});

  @override
  State<CourtDetailPage> createState() => _CourtDetailPageState();
}

class _CourtDetailPageState extends State<CourtDetailPage> {
  late final CourtDetailNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = CourtDetailNotifier(availabilityService: getIt(), matchesService: getIt(), courtId: widget.court.id)..load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  void _openMatch(MatchModel match) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MatchDetailPage(
          match: match,
          homeName: match.homeTeamName ?? '—',
          awayName: match.awayTeamName ?? '—',
          eventName: match.eventName ?? '',
          courtName: widget.court.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(title: widget.court.name, onBack: () => Navigator.of(context).maybePop()),
          Expanded(
            child: ListenableBuilder(
              listenable: _notifier,
              builder: (context, _) => RefreshIndicator(
                onRefresh: _notifier.load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.listBottom),
                  children: [
                    _buildInfoCard(),
                    const SizedBox(height: AppSpacing.section),
                    _buildSectionTitle(LocaleKeys.mobile_courts_schedule_title.tr()),
                    CourtScheduleSection(
                      days: _notifier.days,
                      selectedDay: _notifier.selectedDay,
                      status: _notifier.availabilityStatus,
                      availability: _notifier.availability,
                      onDaySelected: _notifier.selectDay,
                      onRetry: _notifier.loadAvailability,
                    ),
                    const SizedBox(height: AppSpacing.section),
                    _buildSectionTitle(LocaleKeys.mobile_courts_upcoming_title.tr()),
                    CourtUpcomingMatchesSection(
                      status: _notifier.matchesStatus,
                      matches: _notifier.upcomingMatches,
                      onMatchTap: _openMatch,
                      onRetry: _notifier.retryMatches,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// El complejo y la ubicación de la cancha, su descripción y, si se conoce el complejo, el paso a su mapa.
  Widget _buildInfoCard() {
    final court = widget.court;
    final onOpenComplex = widget.onOpenComplex;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (court.sportComplexName?.isNotEmpty ?? false) _InfoLine(icon: Icons.stadium_outlined, text: court.sportComplexName!),
          if (court.location?.isNotEmpty ?? false) _InfoLine(icon: Icons.place_outlined, text: court.location!),
          if (court.description?.isNotEmpty ?? false) _InfoLine(icon: Icons.info_outline, text: court.description!),
          if (onOpenComplex != null) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onOpenComplex,
                icon: const Icon(Icons.map_outlined, size: 18),
                label: Text(LocaleKeys.mobile_courts_view_complex.tr()),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.md),
    child: Text(text, style: AppTextStyles.sectionTitle),
  );
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: context.palette.actionInk),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(text, style: AppTextStyles.body)),
      ],
    ),
  );
}
