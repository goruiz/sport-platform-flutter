import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_limits.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/court_agenda_rules.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/providers/court_agenda_notifier.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/widgets/paged_list_bar.dart';
import 'package:sport_platform/shared/enums/summary_status.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

class CourtAgendaPage extends StatefulWidget {
  final ComplexCourtModel court;
  final String? complexName;

  const CourtAgendaPage({
    super.key,
    required this.court,
    this.complexName,
  });

  @override
  State<CourtAgendaPage> createState() => _CourtAgendaPageState();
}

class _CourtAgendaPageState extends State<CourtAgendaPage> {
  late final _notifier = CourtAgendaNotifier(courtId: widget.court.id);

  @override
  void initState() {
    super.initState();
    _notifier.load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final today = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _notifier.selectedDay,
      firstDate: DateTime(today.year - AgendaLimits.datePickerYearsBefore),
      lastDate: DateTime(today.year + AgendaLimits.datePickerYearsAfter, 12, 31),
      helpText: LocaleKeys.admin_sport_complexes_agenda_day_pick.tr(),
    );
    if (day != null) await _notifier.selectDay(day);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Column(
          children: [
            ListenableBuilder(
              listenable: _notifier,
              builder: (_, _) => ScreenHeader(
                title: LocaleKeys.admin_sport_complexes_agenda_title.tr(
                  namedArgs: {'name': widget.court.name},
                ),
                onBack: () => Navigator.of(context).maybePop(),
              ),
            ),
            if (widget.complexName != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.xs,
                  AppSpacing.page,
                  AppSpacing.sm,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    LocaleKeys.admin_sport_complexes_agenda_complex.tr(
                      namedArgs: {
                        'name': widget.complexName!,
                      },
                    ),
                    style: AppTextStyles.caption.copyWith(
                      color: context.palette.ink3,
                    ),
                  ),
                ),
              ),
            TabBar(
              tabs: [
                Tab(
                  text: LocaleKeys.admin_sport_complexes_agenda_tab_availability.tr(),
                ),
                Tab(
                  text: LocaleKeys.admin_sport_complexes_agenda_tab_matches.tr(),
                ),
              ],
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _notifier,
                builder: (_, _) => TabBarView(
                  children: [
                    _availabilityView(context),
                    _matchesView(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _availabilityView(BuildContext context) {
    final palette = context.palette;
    final status = _notifier.availabilityStatus;
    if (status == SummaryStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (status == SummaryStatus.failed) {
      return ErrorRetry(
        message: LocaleKeys.admin_sport_complexes_agenda_error_availability.tr(),
        onRetry: _notifier.loadAvailability,
      );
    }
    final availability = _notifier.availability;
    if (availability == null) {
      return ErrorRetry(
        message: LocaleKeys.admin_sport_complexes_agenda_error_availability.tr(),
        onRetry: _notifier.loadAvailability,
      );
    }
    final summary = summarizeDay(availability);
    final timeline = buildDayTimeline(availability);
    return Column(
      children: [
        _daySelector(context),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              0,
              AppSpacing.page,
              AppSpacing.listBottom,
            ),
            children: [
              Text(
                LocaleKeys.admin_sport_complexes_agenda_opening_hours.tr(
                  namedArgs: {
                    'hours':
                        '${availability.opensAt} – ${availability.closesAt}',
                  },
                ),
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                LocaleKeys.admin_sport_complexes_agenda_opening_hours_hint.tr(),
                style: AppTextStyles.caption.copyWith(color: palette.ink3),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                LocaleKeys.admin_sport_complexes_agenda_summary_free.tr(
                  namedArgs: {
                    'count': '${summary.freeSlotCount}',
                    'duration': describeDuration(summary.freeMinutes).key.tr(
                      namedArgs: describeDuration(summary.freeMinutes).args,
                    ),
                  },
                ),
                style: AppTextStyles.secondary,
              ),
              Text(
                LocaleKeys.admin_sport_complexes_agenda_summary_matches.tr(
                  namedArgs: {'count': '${summary.matchCount}'},
                ),
                style: AppTextStyles.secondary,
              ),
              const SizedBox(height: AppSpacing.md),
              if (timeline.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(
                    child: Text(
                      LocaleKeys.admin_sport_complexes_agenda_availability_empty.tr(),
                    ),
                  ),
                ),
              for (final entry in timeline)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    child: Row(
                      children: [
                        Icon(
                          entry.kind == AgendaEntryKind.free
                              ? Icons.check_circle_outline
                              : Icons.event_busy_outlined,
                          color: entry.kind == AgendaEntryKind.free
                              ? palette.actionInk
                              : palette.ink2,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                describeTimeRange(
                                  entry.startsAt,
                                  entry.endsAt,
                                ),
                                style: AppTextStyles.cardTitle,
                              ),
                              if (entry.kind == AgendaEntryKind.busy)
                                Text(
                                  describeTeams(
                                        entry.busySlot?.homeTeamName,
                                        entry.busySlot?.awayTeamName,
                                      ) ??
                                      LocaleKeys.admin_sport_complexes_agenda_teams_unknown.tr(),
                                  style: AppTextStyles.caption,
                                ),
                            ],
                          ),
                        ),
                        StatusPill(
                                          label: entry.kind == AgendaEntryKind.free
                                              ? LocaleKeys.admin_sport_complexes_agenda_free.tr()
                                              : (entry.busySlot?.status.label.tr() ?? ''),
                          tone: entry.kind == AgendaEntryKind.free
                              ? StatusTone.ok
                              : StatusTone.info,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _daySelector(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.page,
      AppSpacing.sm,
      AppSpacing.page,
      AppSpacing.sm,
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: LocaleKeys.admin_sport_complexes_agenda_day_previous.tr(),
          onPressed: _notifier.goToPreviousDay,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: TextButton(
            onPressed: _pickDay,
            child: Text(
              _notifier.isToday
                  ? LocaleKeys.admin_sport_complexes_agenda_today.tr()
                  : DateFormatters.friendlyDay(
                      _notifier.selectedDay,
                      context.locale.languageCode,
                    ),
            ),
          ),
        ),
        IconButton(
          tooltip: LocaleKeys.admin_sport_complexes_agenda_day_next.tr(),
          onPressed: _notifier.goToNextDay,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
  );

  Widget _matchesView(BuildContext context) {
    final status = _notifier.matchesStatus;
    if (status == SummaryStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (status == SummaryStatus.failed) {
      return ErrorRetry(
        message: LocaleKeys.admin_sport_complexes_agenda_error_matches.tr(),
        onRetry: _notifier.loadMatches,
      );
    }
    if (_notifier.matches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Text(
            LocaleKeys.admin_sport_complexes_agenda_matches_empty.tr(),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: Text(
            LocaleKeys.admin_sport_complexes_agenda_matches_hint.tr(),
            style: AppTextStyles.caption.copyWith(
              color: context.palette.ink3,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              0,
              AppSpacing.page,
              AppSpacing.listBottom,
            ),
            children: [
              for (final match in _notifier.matchesOfPage)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          describeTeams(
                                match.homeTeamName,
                                match.awayTeamName,
                              ) ??
                              LocaleKeys.admin_sport_complexes_agenda_teams_unknown.tr(),
                          style: AppTextStyles.cardTitle,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          DateFormatters.dateTime(match.matchDate),
                          style: AppTextStyles.caption,
                        ),
                        if (match.eventName != null)
                          Text(match.eventName!, style: AppTextStyles.caption),
                        if (describeScore(match.homeScore, match.awayScore) != null)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: Text(
                              describeScore(match.homeScore, match.awayScore)!,
                              style: AppTextStyles.sectionTitle,
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: StatusPill.forMatch(match.status),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        PagedListBar(
          totalItems: _notifier.matches.length,
          pageIndex: _notifier.matchesPageIndex,
          pageSize: ComplexLimits.agendaMatchesPageSize,
          onPageChanged: _notifier.goToMatchesPage,
        ),
      ],
    );
  }
}
