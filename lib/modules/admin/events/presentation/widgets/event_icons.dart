import 'package:flutter/material.dart';
import 'package:sport_platform/modules/admin/events/domain/event_progress.dart';
import 'package:sport_platform/modules/admin/events/domain/event_workspace_section.dart';

/// Los iconos de lo que se muestra en el espacio de un evento; viven aquí y no en el dominio para que este no dependa de
/// Flutter.
IconData iconOfSection(EventWorkspaceSection section) => switch (section) {
      EventWorkspaceSection.teams => Icons.groups_outlined,
      EventWorkspaceSection.matches => Icons.sports_soccer_outlined,
      EventWorkspaceSection.championship => Icons.emoji_events_outlined,
    };

IconData iconOfNextStep(EventNextStepKind kind) => switch (kind) {
      EventNextStepKind.registerTeams => Icons.groups_outlined,
      EventNextStepKind.generateCalendar => Icons.calendar_month_outlined,
      EventNextStepKind.recordResults => Icons.check_circle_outline,
      EventNextStepKind.continueChampionship => Icons.emoji_events_outlined,
    };
