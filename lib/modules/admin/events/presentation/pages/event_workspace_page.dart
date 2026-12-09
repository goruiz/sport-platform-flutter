import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/modules/admin/events/domain/event_match_group.dart';
import 'package:sport_platform/modules/admin/events/domain/event_progress.dart';
import 'package:sport_platform/modules/admin/events/domain/event_workspace_section.dart';
import 'package:sport_platform/modules/admin/events/presentation/providers/admin_events_notifier.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/championship/event_championship_panel.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/event_step_band.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/matches/event_matches_panel.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/teams/event_teams_panel.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';
import 'package:sport_platform/shared/widgets/underline_tabs.dart';

class EventWorkspacePage extends StatefulWidget {
  final EventModel event;
  final AdminEventsNotifier notifier;

  const EventWorkspacePage({
    super.key,
    required this.event,
    required this.notifier,
  });

  @override
  State<EventWorkspacePage> createState() => _EventWorkspacePageState();
}

class _EventWorkspacePageState extends State<EventWorkspacePage> {
  EventWorkspaceSection _section = EventWorkspaceSection.teams;
  EventMatchGroup? _initialMatchGroup;

  List<EventWorkspaceSection> get _sections => [
        EventWorkspaceSection.teams,
        EventWorkspaceSection.matches,
        if (widget.event.hasChampionship) EventWorkspaceSection.championship,
      ];

  void _changed() => widget.notifier.scheduleActivityReload();

  void _openNextStep(EventNextStep step) {
    setState(() {
      _section = step.section;
      _initialMatchGroup = step.matchGroup;
    });
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(title: widget.event.name, onBack: () => Navigator.of(context).maybePop()),
          ListenableBuilder(
            listenable: widget.notifier,
            builder: (context, _) => _nextStep(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: UnderlineTabs(
              labels: [for (final section in _sections) section.labelKey.tr()],
              selectedIndex: _sections.indexOf(_section),
              onChanged: (index) => setState(() {
                _section = _sections[index];
                _initialMatchGroup = null;
              }),
            ),
          ),
          Expanded(child: _buildPanel()),
        ],
      ),
    );
  }

  Widget _nextStep() {
    final progress = widget.notifier.progressOf(widget.event);
    final step = progress?.nextStep;
    if (step == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xs),
      child: EventStepBand(
        message: step.kind.reasonKey.tr(),
        tone: step.kind.tone,
        actionLabel: step.kind.labelKey.tr(),
        onAction: () => _openNextStep(step),
      ),
    );
  }

  Widget _buildPanel() => switch (_section) {
        EventWorkspaceSection.teams => EventTeamsPanel(event: widget.event, onChanged: _changed),
        EventWorkspaceSection.matches => EventMatchesPanel(
            event: widget.event,
            initialGroup: _initialMatchGroup,
            onChanged: _changed,
            onOpenChampionship: widget.event.hasChampionship
                ? () => setState(() => _section = EventWorkspaceSection.championship)
                : null,
          ),
        EventWorkspaceSection.championship => EventChampionshipPanel(
            event: widget.event,
            onChanged: _changed,
            onOpenMatchesToRecord: () => setState(() {
              _section = EventWorkspaceSection.matches;
              _initialMatchGroup = EventMatchGroup.toRecord;
            }),
          ),
      };
}
