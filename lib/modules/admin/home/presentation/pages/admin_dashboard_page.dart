import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/routes/app_route_factory.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/audit/data/models/audit_entry_model.dart';
import 'package:sport_platform/modules/admin/competition/domain/match_progress.dart';
import 'package:sport_platform/modules/admin/home/data/admin_dashboard_service.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_dashboard_data.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_dashboard_summary.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_menu_sections.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_role_label.dart';
import 'package:sport_platform/modules/admin/holidays/data/models/holiday_model.dart';
import 'package:sport_platform/modules/admin/home/presentation/widgets/admin_menu_section.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/section_header.dart';

class AdminDashboardPage extends StatefulWidget {
  final List<MenuItemModel> menuItems;
  final AdminDashboardService? service;

  /// Dentro del inicio del administrador: sin su propia barra (la pone el inicio, con el menú lateral) y con el saludo
  /// arriba. Como pantalla suelta, abierta desde el menú, lleva su barra y no saluda.
  final bool embedded;

  const AdminDashboardPage({
    super.key,
    this.menuItems = const [],
    this.service,
    this.embedded = false,
  });

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late final AdminDashboardService _service =
      widget.service ?? AdminDashboardService();
  AdminDashboardData? _data;
  DateTime _loadedAt = DateTime.now();
  bool _isLoading = true;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final data = await _service.load();
      if (!mounted) return;
      setState(() {
        _data = data;
        _loadedAt = DateTime.now();
      });
    } catch (error, stackTrace) {
      AppLogger.error('AdminDashboardPage.load', error, stackTrace);
      if (!mounted) return;
      setState(() => _loadError = error);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (widget.embedded) return _buildBody(context, palette);
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.admin_dashboard_title.tr()),
        actions: [
          IconButton(
            tooltip: LocaleKeys.common_retry.tr(),
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(context, palette),
    );
  }

  Widget _buildBody(BuildContext context, AppPalette palette) {
    final data = _data;
    if (data == null) {
      if (_isLoading) return const Center(child: CircularProgressIndicator());
      return ErrorRetry(
        message: LocaleKeys.admin_dashboard_load_error.tr(),
        onRetry: _load,
      );
    }
    final summary = buildAdminDashboardSummary(data, now: _loadedAt);
    return RefreshIndicator(
      onRefresh: _load,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth = constraints.maxWidth > 1120
              ? 1120.0
              : constraints.maxWidth;
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.lg,
              AppSpacing.page,
              AppSpacing.listBottom,
            ),
            child: Center(
              child: SizedBox(
                width: contentWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Intro(
                      loadedAt: _loadedAt,
                      showGreeting: widget.embedded,
                      onRefresh: widget.embedded && !_isLoading ? _load : null,
                    ),
                    if (_loadError != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      _RefreshError(onRetry: _load),
                    ],
                    const SizedBox(height: AppSpacing.section),
                    _Overview(summary: summary),
                    const SizedBox(height: AppSpacing.section),
                    _TodayMatches(matches: data.matches, now: _loadedAt),
                    if (data.holidays != null) ...[
                      const SizedBox(height: AppSpacing.section),
                      _Holidays(data: data),
                    ],
                    if (data.settings != null) ...[
                      const SizedBox(height: AppSpacing.section),
                      _Settings(data: data),
                    ],
                    if (data.audit != null) ...[
                      const SizedBox(height: AppSpacing.section),
                      _RecentActivity(
                        entries: data.audit!.content,
                        total: data.audit!.totalElements,
                      ),
                    ],
                    if (widget.menuItems.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.section),
                      _AdminNavigation(menuItems: widget.menuItems),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  static const double _nameSize = 34;

  final DateTime loadedAt;

  /// Quién es la persona y con qué rol gestiona, sobre el subtítulo (solo en el inicio).
  final bool showGreeting;

  /// Vuelve a leer los datos; null no muestra el botón (la pantalla suelta ya lo tiene en su barra).
  final VoidCallback? onRefresh;

  const _Intro({
    required this.loadedAt,
    this.showGreeting = false,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final user = UserSession.current;
    final localizedDate = DateFormat.yMMMMEEEEd(
      context.locale.toString(),
    ).format(loadedAt);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showGreeting) ...[
          Text(
            adminRoleLabelKey(user).tr(),
            style: AppTextStyles.bodyLarge.copyWith(color: palette.ink2),
          ),
          Text(
            adminDisplayName(user),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.pageTitle.copyWith(
              color: palette.ink,
              fontSize: _nameSize,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          LocaleKeys.admin_dashboard_subtitle.tr(),
          style: AppTextStyles.bodyLarge.copyWith(color: palette.ink2),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: Text(
                LocaleKeys.admin_dashboard_updated_at.tr(args: [localizedDate]),
                style: AppTextStyles.caption.copyWith(color: palette.ink3),
              ),
            ),
            if (onRefresh != null)
              IconButton(
                tooltip: LocaleKeys.common_retry.tr(),
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
              ),
          ],
        ),
      ],
    );
  }
}

class _Overview extends StatelessWidget {
  final AdminDashboardSummary summary;

  const _Overview({required this.summary});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final cards = [
      _Metric(
        title: LocaleKeys.admin_dashboard_active_events.tr(),
        value: '${summary.activeEvents}',
        detail: LocaleKeys.admin_dashboard_events_detail.tr(
          args: ['${summary.upcomingEvents}', '${summary.finishedEvents}'],
        ),
        icon: Icons.emoji_events_outlined,
        color: palette.actionInk,
      ),
      _Metric(
        title: LocaleKeys.admin_dashboard_teams.tr(),
        value: '${summary.activeTeams}',
        detail: LocaleKeys.admin_dashboard_active_of_total.tr(
          args: ['${summary.totalTeams}'],
        ),
        icon: Icons.groups_outlined,
        color: palette.infoInk,
      ),
      _Metric(
        title: LocaleKeys.admin_dashboard_matches_today.tr(),
        value: '${summary.matchesToday}',
        detail: LocaleKeys.admin_dashboard_matches_today_detail.tr(
          args: [
            '${summary.matchesTodayNotStarted}',
            '${summary.totalMatches}',
          ],
        ),
        icon: Icons.event_available_outlined,
        color: palette.liveInk,
      ),
      _Metric(
        title: LocaleKeys.admin_dashboard_pending_results.tr(),
        value: '${summary.awaitingResults}',
        detail: LocaleKeys.admin_dashboard_pending_results_hint.tr(),
        icon: Icons.scoreboard_outlined,
        color: summary.awaitingResults > 0 ? palette.warnInk : palette.ink3,
      ),
      _Metric(
        title: LocaleKeys.admin_dashboard_courts.tr(),
        value: summary.totalCourts?.toString() ?? '—',
        detail: summary.totalComplexes == null
            ? LocaleKeys.admin_dashboard_optional_unavailable.tr()
            : LocaleKeys.admin_dashboard_complexes.tr(
                args: ['${summary.totalComplexes}'],
              ),
        icon: Icons.stadium_outlined,
        color: palette.actionInk,
      ),
      _Metric(
        title: LocaleKeys.admin_dashboard_users.tr(),
        value: summary.totalUsers?.toString() ?? '—',
        detail: LocaleKeys.admin_dashboard_accounts_hint.tr(),
        icon: Icons.people_outline,
        color: palette.infoInk,
      ),
      _Metric(
        title: LocaleKeys.admin_dashboard_holidays.tr(),
        value: summary.upcomingHolidays?.toString() ?? '—',
        detail: LocaleKeys.admin_dashboard_holidays_hint.tr(),
        icon: Icons.beach_access_outlined,
        color: palette.warnInk,
      ),
      _Metric(
        title: LocaleKeys.admin_dashboard_audit.tr(),
        value: summary.totalAuditEntries?.toString() ?? '—',
        detail: LocaleKeys.admin_dashboard_audit_hint.tr(),
        icon: Icons.history,
        color: palette.ink2,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 540
            ? 2
            : 1;
        final spacing = AppSpacing.md;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: LocaleKeys.admin_dashboard_overview.tr()),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final card in cards)
                  SizedBox(
                    width: cardWidth,
                    child: _MetricCard(metric: card),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _MatchProgressSummary(summary: summary),
          ],
        );
      },
    );
  }
}

class _Metric {
  final String title;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;

  const _Metric({
    required this.title,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });
}

class _MetricCard extends StatelessWidget {
  final _Metric metric;

  const _MetricCard({required this.metric});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: metric.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(metric.icon, color: metric.color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(color: palette.ink2),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  metric.value,
                  style: AppTextStyles.pageTitle.copyWith(
                    color: palette.ink,
                    fontSize: 28,
                  ),
                ),
                Text(
                  metric.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(color: palette.ink3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchProgressSummary extends StatelessWidget {
  final AdminDashboardSummary summary;

  const _MatchProgressSummary({required this.summary});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.md,
        children: [
          for (final progress in MatchProgress.values)
            _ProgressCount(
              label: progress.label.tr(),
              count: summary.matchesByProgress[progress] ?? 0,
              color: palette.inkOf(progress.tone),
            ),
          _ProgressCount(
            label: LocaleKeys.admin_dashboard_goals.tr(),
            count: summary.totalGoals,
            color: palette.actionInk,
          ),
        ],
      ),
    );
  }
}

class _ProgressCount extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _ProgressCount({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('$count', style: AppTextStyles.cardTitle.copyWith(color: color)),
      const SizedBox(width: AppSpacing.xs),
      Text(
        label,
        style: AppTextStyles.caption.copyWith(color: context.palette.ink2),
      ),
    ],
  );
}

class _TodayMatches extends StatelessWidget {
  final List<MatchModel> matches;
  final DateTime now;

  const _TodayMatches({required this.matches, required this.now});

  @override
  Widget build(BuildContext context) {
    final today = DateTime(now.year, now.month, now.day);
    final todayMatches = matches.where((match) {
      final progress = classifyMatch(match, now);
      return match.matchDate.year == today.year &&
          match.matchDate.month == today.month &&
          match.matchDate.day == today.day &&
          progress != MatchProgress.onHold &&
          progress != MatchProgress.cancelled;
    }).toList()..sort((a, b) => a.matchDate.compareTo(b.matchDate));
    final visible = todayMatches.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: LocaleKeys.admin_dashboard_today_schedule.tr()),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: visible.isEmpty
              ? _EmptySection(
                  icon: Icons.event_busy_outlined,
                  title: LocaleKeys.admin_dashboard_no_matches_today.tr(),
                )
              : Column(
                  children: [
                    for (var index = 0; index < visible.length; index++) ...[
                      if (index > 0) const Divider(height: AppSpacing.xxl),
                      _MatchRow(match: visible[index], now: now),
                    ],
                    if (todayMatches.length > visible.length) ...[
                      const SizedBox(height: AppSpacing.md),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          LocaleKeys.admin_dashboard_more_matches.tr(
                            args: ['${todayMatches.length - visible.length}'],
                          ),
                          style: AppTextStyles.caption.copyWith(
                            color: context.palette.ink3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _MatchRow extends StatelessWidget {
  final MatchModel match;
  final DateTime now;

  const _MatchRow({required this.match, required this.now});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final time = DateFormat.Hm(
      context.locale.toString(),
    ).format(match.matchDate);
    final progress = classifyMatch(match, now);
    return Row(
      children: [
        SizedBox(
          width: 56,
          child: Text(
            time,
            style: AppTextStyles.cardTitle.copyWith(color: palette.actionInk),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            '${match.homeTeamName ?? LocaleKeys.admin_dashboard_home_team.tr()}  ·  ${match.awayTeamName ?? LocaleKeys.admin_dashboard_away_team.tr()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(color: palette.ink),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          match.hasScore
              ? '${match.homeScore} – ${match.awayScore}'
              : progress.label.tr(),
          style: AppTextStyles.caption.copyWith(
            color: palette.inkOf(progress.tone),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Holidays extends StatelessWidget {
  final AdminDashboardData data;

  const _Holidays({required this.data});

  @override
  Widget build(BuildContext context) {
    final holidays = data.holidays!;
    final today = DateTime.now();
    final upcoming =
        holidays
            .where(
              (holiday) =>
                  holiday.recurring ||
                  !holiday.lastDay.isBefore(
                    DateTime(today.year, today.month, today.day),
                  ),
            )
            .toList()
          ..sort(
            (a, b) => _nextOccurrence(
              a,
              today,
            ).compareTo(_nextOccurrence(b, today)),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: LocaleKeys.admin_dashboard_calendar.tr()),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: upcoming.isEmpty
              ? _EmptySection(
                  icon: Icons.event_available_outlined,
                  title: LocaleKeys.admin_dashboard_no_holidays.tr(),
                )
              : Column(
                  children: [
                    for (final holiday in upcoming.take(4))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.beach_access_outlined),
                        title: Text(
                          holiday.name,
                          style: AppTextStyles.cardTitle,
                        ),
                        subtitle: Text(
                          DateFormat.yMMMd(context.locale.toString()).format(
                            _nextOccurrence(holiday, today),
                          ),
                          style: AppTextStyles.caption.copyWith(
                            color: context.palette.ink3,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  DateTime _nextOccurrence(HolidayModel holiday, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final date = holiday.date;
    if (!holiday.recurring ||
        !holiday.lastDay.isBefore(today) ||
        !date.isBefore(today)) {
      return date;
    }
    var occurrence = DateTime(today.year, date.month, date.day);
    if (occurrence.isBefore(today)) {
      occurrence = DateTime(today.year + 1, date.month, date.day);
    }
    return occurrence;
  }
}

class _Settings extends StatelessWidget {
  final AdminDashboardData data;

  const _Settings({required this.data});

  @override
  Widget build(BuildContext context) {
    final settings = data.settings!;
    final values = settings.values;
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: LocaleKeys.admin_dashboard_match_rules.tr()),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (settings.inheritedFromPlatform)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(
                    LocaleKeys.admin_dashboard_inherited_rules.tr(),
                    style: AppTextStyles.caption.copyWith(color: palette.ink3),
                  ),
                ),
              _RuleRow(
                label: LocaleKeys.admin_dashboard_substitutions.tr(),
                value: '${values.maxSubstitutions}',
              ),
              _RuleRow(
                label: LocaleKeys.admin_dashboard_match_wait.tr(),
                value: LocaleKeys.admin_dashboard_minutes_value.tr(
                  args: ['${values.matchWaitMinutes}'],
                ),
              ),
              _RuleRow(
                label: LocaleKeys.admin_dashboard_draws_allowed.tr(),
                value:
                    (values.drawsAllowed
                            ? LocaleKeys.admin_dashboard_yes
                            : LocaleKeys.admin_dashboard_no)
                        .tr(),
              ),
              _RuleRow(
                label: LocaleKeys.admin_dashboard_penalties.tr(),
                value:
                    (values.penaltiesEnabled
                            ? LocaleKeys.admin_dashboard_yes
                            : LocaleKeys.admin_dashboard_no)
                        .tr(),
              ),
              _RuleRow(
                label: LocaleKeys.admin_dashboard_extra_time.tr(),
                value: LocaleKeys.admin_dashboard_minutes_value.tr(
                  args: ['${values.extraTimeMinutes}'],
                ),
              ),
              _RuleRow(
                label: LocaleKeys.admin_dashboard_dispute_window.tr(),
                value: LocaleKeys.admin_dashboard_hours_value.tr(
                  args: ['${values.disputeWindowHours}'],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  final String label;
  final String value;

  const _RuleRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(color: context.palette.ink2),
          ),
        ),
        Text(
          value,
          style: AppTextStyles.cardTitle.copyWith(color: context.palette.ink),
        ),
      ],
    ),
  );
}

class _RecentActivity extends StatelessWidget {
  final List<AuditEntryModel> entries;
  final int total;

  const _RecentActivity({required this.entries, required this.total});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: LocaleKeys.admin_dashboard_recent_activity.tr()),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: entries.isEmpty
              ? _EmptySection(
                  icon: Icons.history,
                  title: LocaleKeys.admin_dashboard_no_activity.tr(),
                )
              : Column(
                  children: [
                    for (var index = 0; index < entries.length; index++) ...[
                      if (index > 0) const Divider(height: AppSpacing.xxl),
                      _AuditRow(entry: entries[index]),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          LocaleKeys.admin_dashboard_audit_total.tr(args: ['$total']),
          textAlign: TextAlign.end,
          style: AppTextStyles.caption.copyWith(color: palette.ink3),
        ),
      ],
    );
  }
}

class _AuditRow extends StatelessWidget {
  final AuditEntryModel entry;

  const _AuditRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final action = entry.action?.translationKey.tr() ?? entry.actionCode;
    final entity =
        entry.entityType?.translationKey.tr() ?? entry.entityTypeCode;
    final date = DateFormat.yMMMd(
      context.locale.toString(),
    ).add_Hm().format(entry.occurredAt);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.change_circle_outlined,
          color: entry.action?.tone == null
              ? palette.ink3
              : palette.inkOf(entry.action!.tone),
          size: 20,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${entry.actorName ?? LocaleKeys.admin_dashboard_unknown_actor.tr()} · $action $entity',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(color: palette.ink),
              ),
              if (entry.label?.isNotEmpty == true)
                Text(
                  entry.label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(color: palette.ink2),
                ),
              Text(
                date,
                style: AppTextStyles.caption.copyWith(color: palette.ink3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdminNavigation extends StatelessWidget {
  final List<MenuItemModel> menuItems;

  const _AdminNavigation({required this.menuItems});

  @override
  Widget build(BuildContext context) {
    final sections = buildAdminMenuSections(menuItems);
    if (sections.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: LocaleKeys.admin_dashboard_management.tr()),
        for (final section in sections)
          AdminMenuSection(
            title:
                section.group?.localizedName ??
                LocaleKeys.admin_home_section_loose.tr(),
            screens: section.screens,
            onOpen: (screen) => AppRouteFactory.navigateTo(context, screen),
          ),
      ],
    );
  }
}

class _EmptySection extends StatelessWidget {
  final IconData icon;
  final String title;

  const _EmptySection({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
    child: Column(
      children: [
        Icon(icon, size: 30, color: context.palette.ink3),
        const SizedBox(height: AppSpacing.sm),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: context.palette.ink2),
        ),
      ],
    ),
  );
}

class _RefreshError extends StatelessWidget {
  final VoidCallback onRetry;

  const _RefreshError({required this.onRetry});

  @override
  Widget build(BuildContext context) => AppCard(
    accent: context.palette.warn,
    child: Row(
      children: [
        Expanded(
          child: Text(
            LocaleKeys.admin_dashboard_refresh_error.tr(),
            style: AppTextStyles.body.copyWith(color: context.palette.ink),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          child: Text(LocaleKeys.common_retry.tr()),
        ),
      ],
    ),
  );
}
