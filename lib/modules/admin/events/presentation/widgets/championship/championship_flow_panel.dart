import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_rules.dart';
import 'package:sport_platform/modules/admin/events/presentation/utils/admin_text_translation.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/championship_action.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/phase_status.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Dónde va el campeonato: sus etapas en orden y el único paso que el administrador puede dar a continuación.
class ChampionshipFlowPanel extends StatelessWidget {
  final ChampionshipModel championship;

  /// Una acción está en vuelo: todos los botones esperan.
  final bool isBusy;
  final VoidCallback onRunNext;
  final VoidCallback onDrawGroups;
  final VoidCallback onSetupCalendar;

  /// Lleva a la lista de partidos, donde se escriben los resultados que el campeonato espera.
  final VoidCallback onViewMatches;

  const ChampionshipFlowPanel({
    super.key,
    required this.championship,
    required this.isBusy,
    required this.onRunNext,
    required this.onDrawGroups,
    required this.onSetupCalendar,
    required this.onViewMatches,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PhaseSteps(phases: championship.phases),
        const SizedBox(height: AppSpacing.md),
        _NextStepCard(
          championship: championship,
          isBusy: isBusy,
          onRunNext: onRunNext,
          onDrawGroups: onDrawGroups,
          onSetupCalendar: onSetupCalendar,
          onViewMatches: onViewMatches,
        ),
      ],
    );
  }
}

/// Las etapas una tras otra con su estado; en un teléfono angosto pasan a la línea de abajo.
class _PhaseSteps extends StatelessWidget {
  final List<PhaseModel> phases;

  const _PhaseSteps({required this.phases});

  static StatusTone _toneOf(PhaseStatus status) => switch (status) {
        PhaseStatus.pending => StatusTone.mute,
        PhaseStatus.ready => StatusTone.info,
        PhaseStatus.inProgress => StatusTone.warn,
        PhaseStatus.finished => StatusTone.ok,
      };

  static String _statusKey(PhaseStatus status) => switch (status) {
        PhaseStatus.pending => LocaleKeys.admin_championship_status_pending,
        PhaseStatus.ready => LocaleKeys.admin_championship_status_ready,
        PhaseStatus.inProgress => LocaleKeys.admin_championship_status_in_progress,
        PhaseStatus.finished => LocaleKeys.admin_championship_status_finished,
      };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var index = 0; index < phases.length; index++) ...[
          if (index > 0) Icon(Icons.arrow_forward, size: AppSpacing.lg, color: palette.ink3),
          Text(phases[index].phase.translationKey.tr(), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
          StatusPill(label: _statusKey(phases[index].status).tr(), tone: _toneOf(phases[index].status)),
        ],
      ],
    );
  }
}

/// El mensaje del siguiente paso y los botones que corresponden: ver partidos, sortear grupos, y configurar o generar.
class _NextStepCard extends StatelessWidget {
  final ChampionshipModel championship;
  final bool isBusy;
  final VoidCallback onRunNext;
  final VoidCallback onDrawGroups;
  final VoidCallback onSetupCalendar;
  final VoidCallback onViewMatches;

  const _NextStepCard({
    required this.championship,
    required this.isBusy,
    required this.onRunNext,
    required this.onDrawGroups,
    required this.onSetupCalendar,
    required this.onViewMatches,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final step = describeNextStep(championship);
    final buttons = _buildButtons(step);
    return AppCard(
      accent: palette.fillOf(step.tone),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(step.message.translate(), style: AppTextStyles.body.copyWith(color: palette.ink)),
          if (buttons.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: buttons),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildButtons(NextStepView step) {
    final isWaitingForResults = championship.nextStep?.action == ChampionshipAction.waitingResults;
    final runLabel = step.runLabel;
    return [
      // Los resultados se escriben en la lista de partidos: un toque lleva allí.
      if (isWaitingForResults)
        FilledButton.icon(
          onPressed: onViewMatches,
          icon: const Icon(Icons.event_note_outlined),
          label: Text(LocaleKeys.admin_championship_actions_view_matches.tr()),
        ),
      if (canDrawGroups(championship))
        OutlinedButton.icon(
          onPressed: isBusy ? null : onDrawGroups,
          icon: const Icon(Icons.shuffle),
          label: Text((championship.groupsDrawn ? LocaleKeys.admin_championship_actions_redraw_groups : LocaleKeys.admin_championship_actions_draw_groups).tr()),
        ),
      // Un solo botón para la primera vez: se configura el calendario y, al guardarlo, se generan los partidos.
      if (step.needsCalendarSetup)
        FilledButton.icon(
          onPressed: isBusy ? null : onSetupCalendar,
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text(LocaleKeys.admin_championship_actions_setup_and_generate.tr()),
        )
      else if (runLabel != null)
        FilledButton.icon(
          onPressed: isBusy || !step.canRun ? null : onRunNext,
          icon: isBusy ? const _BusyIndicator() : const Icon(Icons.play_arrow),
          label: Text(runLabel.translate()),
        ),
    ];
  }
}

class _BusyIndicator extends StatelessWidget {
  const _BusyIndicator();

  @override
  Widget build(BuildContext context) =>
      const SizedBox.square(dimension: AppSpacing.lg, child: CircularProgressIndicator(strokeWidth: AppSpacing.hairline));
}
