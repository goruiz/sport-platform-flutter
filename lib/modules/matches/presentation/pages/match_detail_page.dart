import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/app_constants.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/services/external_launcher.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/core/utils/external_links.dart';
import 'package:sport_platform/modules/courts/data/datasource/court_availability_service.dart';
import 'package:sport_platform/modules/courts/data/datasource/courts_service.dart';
import 'package:sport_platform/modules/matches/data/datasource/match_attendance_service.dart';
import 'package:sport_platform/modules/matches/data/datasource/match_disputes_service.dart';
import 'package:sport_platform/modules/matches/data/datasource/match_events_service.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/modules/matches/presentation/providers/match_attendance_notifier.dart';
import 'package:sport_platform/modules/matches/presentation/providers/match_detail_notifier.dart';
import 'package:sport_platform/modules/matches/presentation/providers/match_result_dispute_notifier.dart';
import 'package:sport_platform/modules/matches/presentation/providers/match_venue_notifier.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_attendance_card.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_result_dispute_card.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_result_dispute_sheet.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_scoreboard.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_timeline.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_venue_card.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/sport_complexes/data/datasource/sport_complexes_service.dart';
import 'package:sport_platform/modules/users/data/providers/account_capabilities_notifier.dart';
import 'package:sport_platform/shared/enums/summary_status.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/brand_header.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/hero_icon_button.dart';
import 'package:sport_platform/shared/widgets/section_header.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// El detalle de un partido: la cabecera verde con los equipos, el marcador (o la hora) y el lugar; las acciones (compartir,
/// al calendario, cómo llegar); la asistencia del jugador, el lugar con su mapa y la cronología de goles, asistencias,
/// tarjetas y cambios. Solo lectura: el organizador registra esos eventos desde el panel.
class MatchDetailPage extends StatefulWidget {
  final MatchModel match;
  final String homeName;
  final String awayName;
  final String eventName;
  final String? courtName;

  const MatchDetailPage({
    super.key,
    required this.match,
    required this.homeName,
    required this.awayName,
    this.eventName = '',
    this.courtName,
  });

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage> {
  late final MatchDetailNotifier _notifier;
  late final MatchAttendanceNotifier _attendance;
  late final MatchResultDisputeNotifier _dispute;
  late final MatchVenueNotifier _venue;

  @override
  void initState() {
    super.initState();
    _notifier = MatchDetailNotifier(
      service: getIt<MatchEventsService>(),
      matchId: widget.match.id,
    )..load();
    _attendance = MatchAttendanceNotifier(
      playersService: getIt<PlayersService>(),
      service: getIt<MatchAttendanceService>(),
      match: widget.match,
    )..load();
    _dispute = MatchResultDisputeNotifier(
      capabilities: getIt<AccountCapabilitiesNotifier>(),
      playersService: getIt<PlayersService>(),
      service: getIt<MatchDisputesService>(),
      match: widget.match,
    )..load();
    _venue = MatchVenueNotifier(
      courtsService: getIt<CourtsService>(),
      complexesService: getIt<SportComplexesService>(),
      availabilityService: getIt<CourtAvailabilityService>(),
      courtId: widget.match.courtId,
      matchDate: widget.match.matchDate,
    )..load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    _attendance.dispose();
    _dispute.dispose();
    _venue.dispose();
    super.dispose();
  }

  /// Guarda lo que el jugador responde (o quita su respuesta) y, si el backend lo rechaza, dice por qué.
  Future<void> _saveAttendance(Future<String?> Function() save) async {
    final problemKey = await save();
    if (!mounted || problemKey == null) return;
    AppSnackbar.error(context, problemKey.tr());
  }

  /// El lugar que se dice en la cabecera: la cancha o, si no hay, lo que escribió el organizador.
  String? get _placeText {
    final place = _venue.venue?.title ?? widget.courtName ?? widget.match.location;
    return place == null || place.isEmpty ? null : place;
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([_notifier, _attendance, _dispute, _venue]),
        builder: (context, _) => RefreshIndicator(
          onRefresh: () => Future.wait([
            _notifier.load(),
            _attendance.load(),
            _dispute.load(forceCapabilities: true),
            _venue.load(),
          ]),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
            children: [
              _buildHeader(),
              HeroOverlap(
                overlap: BrandHeaderVariant.match.overlap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildActions(),
                      ..._buildAttendance(),
                      ..._buildVenue(),
                      ..._buildTimeline(),
                      ..._buildResultDispute(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- cabecera

  Widget _buildHeader() {
    final match = widget.match;
    final place = _placeText;
    final palette = context.palette;
    return BrandHeader(
      variant: BrandHeaderVariant.match,
      child: Column(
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
                  widget.eventName,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.secondary.copyWith(color: palette.onHero2, fontWeight: FontWeight.w600),
                ),
              ),
              HeroIconButton(icon: Icons.ios_share, semanticLabel: LocaleKeys.match_detail_share.tr(), onTap: _share),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          MatchScoreboard(
            match: match,
            homeName: widget.homeName,
            awayName: widget.awayName,
            large: true,
            onHero: true,
            statusPill: _buildStatusPill(),
          ),
          if (place != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: palette.onHero2),
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: Text(place, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.secondary.copyWith(color: palette.onHero2, fontWeight: FontWeight.w500))),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// La pastilla sobre el marcador: «En vivo», «Finalizado» o cuánto falta. Un partido aplazado o cancelado dice su estado.
  Widget _buildStatusPill() {
    final match = widget.match;
    final isUpcoming = matchRowPhaseOf(match) == MatchRowPhase.upcoming;
    final hasFirmSchedule = MatchScoreboard.hasFirmSchedule(match.status);
    if (isUpcoming && hasFirmSchedule && match.matchDate.isAfter(DateTime.now())) {
      final description = MatchCountdown.until(match.matchDate, DateTime.now()).description;
      final time = description.key.tr(namedArgs: description.args);
      return StatusPill(label: LocaleKeys.match_ticket_countdown.tr(namedArgs: {'time': time}), tone: StatusTone.mute, onHero: true);
    }
    return StatusPill.forMatch(match.status, onHero: true);
  }

  // ---------------------------------------------------------------- acciones

  /// Compartir el partido, agregarlo al calendario (si aún no se juega) y abrir cómo llegar (si el complejo tiene ubicación).
  Widget _buildActions() {
    final venue = _venue.venue;
    return Row(
      children: [
        Expanded(child: _ActionTile(icon: Icons.ios_share, label: LocaleKeys.match_detail_share.tr(), onTap: _share)),
        if (!widget.match.hasScore) ...[
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: _ActionTile(icon: Icons.edit_calendar_outlined, label: LocaleKeys.match_detail_add_to_calendar.tr(), onTap: _addToCalendar)),
        ],
        if (venue != null && venue.hasMapPosition) ...[
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: _ActionTile(icon: Icons.directions_outlined, label: LocaleKeys.match_detail_directions.tr(), onTap: () => _openDirections(venue))),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------- asistencia, lugar

  /// La asistencia, solo para quien juega en uno de los equipos del partido: nadie más la ve.
  List<Widget> _buildAttendance() {
    if (!_attendance.isParticipant) return const [];
    final attendance = _attendance.attendance;
    if (_attendance.status == SummaryStatus.loading) return const [];
    if (_attendance.status == SummaryStatus.failed || attendance == null) {
      return [
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  (_attendance.loadErrorKey ?? LocaleKeys.match_detail_attendance_error_load).tr(),
                  style: AppTextStyles.body.copyWith(color: context.palette.ink2),
                ),
              ),
              TextButton(onPressed: _attendance.load, child: Text(LocaleKeys.common_retry.tr())),
            ],
          ),
        ),
      ];
    }
    return [
      const SizedBox(height: AppSpacing.md),
      MatchAttendanceCard(
        attendance: attendance,
        myTeamId: _attendance.myTeamId,
        canAnswer: _attendance.canAnswer,
        isSaving: _attendance.isSaving,
        onAnswer: (status) => _saveAttendance(() => _attendance.answer(status)),
        onClearAnswer: () => _saveAttendance(_attendance.clearAnswer),
      ),
    ];
  }

  /// «El lugar»: solo si se pudo leer la cancha del partido.
  List<Widget> _buildVenue() {
    final venue = _venue.venue;
    if (venue == null) return const [];
    return [const SizedBox(height: AppSpacing.md), MatchVenueCard(venue: venue)];
  }

  // ---------------------------------------------------------------- cronología

  List<Widget> _buildTimeline() {
    // Un partido que aún no se juega no tiene cronología que mostrar.
    if (matchRowPhaseOf(widget.match) == MatchRowPhase.upcoming) return const [];
    return [
      const SizedBox(height: AppSpacing.section),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: SectionHeader(title: LocaleKeys.match_detail_timeline.tr()),
      ),
      const SizedBox(height: AppSpacing.md),
      ..._buildTimelineBody(),
    ];
  }

  List<Widget> _buildTimelineBody() {
    if (_notifier.loading && _notifier.events.isEmpty) {
      return const [Padding(padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl), child: Center(child: CircularProgressIndicator()))];
    }
    final error = _notifier.error;
    if (error != null) return [ErrorRetry(message: error.tr(), onRetry: _notifier.load)];
    if (_notifier.events.isEmpty) {
      return [
        EmptyState(
          icon: Icons.sports_soccer_outlined,
          title: LocaleKeys.match_detail_empty_title.tr(),
          subtitle: LocaleKeys.match_detail_empty_subtitle.tr(),
        ),
      ];
    }
    return [MatchTimeline(match: widget.match, events: _notifier.events)];
  }

  // ---------------------------------------------------------------- disputa del resultado

  /// «¿Hay un problema con el resultado?», solo para el dirigente de uno de los equipos del partido: nadie más lo ve. Sin
  /// avisos es un enlace discreto bajo la cronología; con avisos, la tarjeta con el estado del último.
  List<Widget> _buildResultDispute() {
    if (_dispute.status == SummaryStatus.loading) return const [];
    if (_dispute.status == SummaryStatus.failed) {
      return [
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  (_dispute.loadErrorKey ?? LocaleKeys.match_detail_dispute_error_load).tr(),
                  style: AppTextStyles.body.copyWith(color: context.palette.ink2),
                ),
              ),
              TextButton(onPressed: _dispute.load, child: Text(LocaleKeys.common_retry.tr())),
            ],
          ),
        ),
      ];
    }
    if (!_dispute.isAvailable) return const [];
    if (_dispute.disputes.isEmpty) {
      return [
        const SizedBox(height: AppSpacing.xl),
        TextButton.icon(
          onPressed: _dispute.isSaving ? null : _reportResultProblem,
          icon: const Icon(Icons.flag_outlined, size: 16),
          label: Text(LocaleKeys.match_detail_dispute_title.tr()),
          style: TextButton.styleFrom(foregroundColor: context.palette.ink3),
        ),
      ];
    }
    return [
      const SizedBox(height: AppSpacing.xl),
      MatchResultDisputeCard(
        disputes: _dispute.disputes,
        homeName: widget.homeName,
        awayName: widget.awayName,
        isSaving: _dispute.isSaving,
        onReport: _reportResultProblem,
      ),
    ];
  }

  /// Abre el formulario del aviso y, si se envió, lo confirma.
  Future<void> _reportResultProblem() async {
    final wasSent = await MatchResultDisputeSheet.show(
      context: context,
      match: widget.match,
      homeName: widget.homeName,
      awayName: widget.awayName,
      onSend: _dispute.report,
    );
    if (!mounted || wasSent != true) return;
    AppSnackbar.success(context, LocaleKeys.match_detail_dispute_sent.tr());
  }

  // ---------------------------------------------------------------- compartir y calendario

  /// El resultado si ya hay, y si no, quién juega con quién y cuándo.
  String _shareText() {
    final match = widget.match;
    final headline = match.hasScore ? _shareResultHeadline(match) : LocaleKeys.match_detail_share_upcoming.tr(args: [widget.homeName, widget.awayName]);
    return [
      headline,
      if (widget.eventName.isNotEmpty) widget.eventName,
      DateFormatters.dateTime(match.matchDate),
      ?_placeText,
    ].join('\n');
  }

  /// «⚽ Local 2 – 2 Visitante», con «(penales: 4 – 3)» al final si el partido se definió en una tanda.
  String _shareResultHeadline(MatchModel match) {
    final teamsAndScore = [widget.homeName, '${match.homeScore}', '${match.awayScore}', widget.awayName];
    if (!match.hasPenaltyShootout) return LocaleKeys.match_detail_share_result.tr(args: teamsAndScore);
    return LocaleKeys.match_detail_share_result_penalties.tr(args: [...teamsAndScore, '${match.homePenaltyScore}', '${match.awayPenaltyScore}']);
  }

  Future<void> _share() async {
    final shared = await ExternalLauncher.shareText(_shareText());
    if (!shared && mounted) AppSnackbar.error(context, LocaleKeys.match_detail_action_error.tr());
  }

  Future<void> _addToCalendar() async {
    final match = widget.match;
    final uri = ExternalLinks.calendarEvent(
      title: LocaleKeys.match_detail_calendar_title.tr(args: [widget.homeName, widget.awayName]),
      start: match.matchDate,
      end: match.endsAt ?? match.matchDate.add(AppConstants.defaultMatchDuration.value),
      location: _placeText,
      details: widget.eventName,
    );
    final opened = await ExternalLauncher.open(uri);
    if (!opened && mounted) AppSnackbar.error(context, LocaleKeys.match_detail_action_error.tr());
  }

  Future<void> _openDirections(MatchVenue venue) async {
    final opened = await ExternalLauncher.open(ExternalLinks.directionsTo(latitude: venue.latitude!, longitude: venue.longitude!));
    if (!opened && mounted) AppSnackbar.error(context, LocaleKeys.match_detail_action_error.tr());
  }
}

/// Una de las acciones superpuestas a la cabecera: un icono sobre su nombre, en una tarjeta con sombra.
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(AppRadius.row);
    return Semantics(
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(color: palette.surface, borderRadius: radius, border: Border.all(color: palette.line), boxShadow: palette.shadowLarge),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.tight),
                child: Column(
                  children: [
                    Icon(icon, color: palette.actionInk, size: 20),
                    const SizedBox(height: AppSpacing.tight),
                    Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.footnote.copyWith(color: palette.ink, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
