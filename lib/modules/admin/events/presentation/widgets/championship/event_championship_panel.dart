import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_section.dart';
import 'package:sport_platform/modules/admin/events/presentation/providers/championship_notifier.dart';
import 'package:sport_platform/modules/admin/events/presentation/utils/championship_failure_text.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/championship/championship_bracket_view.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/championship/championship_flow_panel.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/championship/championship_rounds_view.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/championship/championship_tables_view.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/schedule/schedule_generator_panel.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/toned_notice.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';
import 'package:sport_platform/shared/widgets/underline_tabs.dart';

/// La pestaña «Campeonato» del espacio de trabajo de un evento (fases, tablas, llave, jornadas, sorteo de grupos y generación
/// fase a fase). **Contrato fijo** (lo usa `EventWorkspacePage`): conserva el nombre y el constructor.
///
/// Se dibuja dentro de un desplazamiento propio, así sirve igual en una pestaña de alto fijo que dentro de otra lista.
class EventChampionshipPanel extends StatefulWidget {
  final EventModel event;

  /// Avisa de cada cambio (fase generada, grupos sorteados…) para que el evento relea su avance.
  final VoidCallback? onChanged;

  /// Pide ir a la pestaña «Partidos» ya filtrada a los que esperan resultado.
  final VoidCallback? onOpenMatchesToRecord;

  const EventChampionshipPanel({super.key, required this.event, this.onChanged, this.onOpenMatchesToRecord});

  @override
  State<EventChampionshipPanel> createState() => _EventChampionshipPanelState();
}

class _EventChampionshipPanelState extends State<EventChampionshipPanel> {
  static const int _skeletonBlocks = 3;
  static const double _skeletonHeight = 96;

  final ChampionshipNotifier _notifier = ChampionshipNotifier();

  bool _isCalendarOpen = false;

  /// El calendario se configura como primer paso de generar los partidos: al guardarlo se generan.
  bool _generatesAfterSavingCalendar = false;

  @override
  void initState() {
    super.initState();
    _notifier.load(widget.event.id);
  }

  @override
  void didUpdateWidget(EventChampionshipPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.event.id != widget.event.id) {
      _isCalendarOpen = false;
      _notifier.load(widget.event.id);
    }
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  Future<void> _generateNext() => _runAction(
        _notifier.generateNext,
        successKey: LocaleKeys.admin_championship_messages_generated,
        failureKey: LocaleKeys.admin_championship_errors_generate,
      );

  Future<void> _drawGroups() => _runAction(
        _notifier.drawGroups,
        successKey: LocaleKeys.admin_championship_messages_groups_drawn,
        failureKey: LocaleKeys.admin_championship_errors_draw_groups,
      );

  Future<void> _chooseAdvancingTeam(String matchId, String teamId) => _runAction(
        () => _notifier.chooseAdvancingTeam(matchId: matchId, teamId: teamId),
        successKey: LocaleKeys.admin_championship_messages_advancing_team_set,
        failureKey: LocaleKeys.admin_championship_errors_set_advancing_team,
      );

  /// Hace una acción del campeonato, avisa del resultado o del motivo del rechazo y, si salió bien, avisa al evento.
  Future<void> _runAction(Future<void> Function() action, {required String successKey, required String failureKey}) async {
    final succeeded = await runAdminAction(
      context,
      action,
      successMessage: successKey.tr(),
      errorMessage: (failure) => describeChampionshipFailure(failure, fallbackKey: failureKey),
      errorFallbackKey: failureKey,
    );
    if (succeeded) widget.onChanged?.call();
  }

  /// Configurar el calendario por primera vez es el paso previo a generar los partidos; después solo se cambia.
  void _openCalendar(ChampionshipModel championship) {
    setState(() {
      _generatesAfterSavingCalendar = !championship.scheduleConfigured;
      _isCalendarOpen = true;
    });
  }

  void _closeCalendar() => setState(() => _isCalendarOpen = false);

  Future<void> _onCalendarSaved() async {
    final generatesNext = _generatesAfterSavingCalendar;
    // Desde ahora se pueden generar partidos: el backend lo dice con que exista la configuración, no hace falta preguntarle.
    _notifier.markScheduleConfigured();
    setState(() => _isCalendarOpen = false);
    if (generatesNext) {
      await _generateNext();
    } else if (mounted) {
      AppSnackbar.success(context, LocaleKeys.admin_championship_messages_calendar_saved.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ListenableBuilder(
      listenable: _notifier,
      builder: (context, _) {
        final errorKey = _notifier.errorKey;
        if (errorKey != null) return ErrorRetry(message: errorKey.tr(), onRetry: () => _notifier.load(widget.event.id));
        final championship = _notifier.championship;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.listBottom),
          child: _notifier.isLoading || championship == null ? _buildSkeleton() : _buildContent(championship),
        );
      },
    );
  }

  Widget _buildSkeleton() => Column(
        children: [
          for (var block = 0; block < _skeletonBlocks; block++) ...[
            const SkeletonBox(height: _skeletonHeight),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      );

  Widget _buildContent(ChampionshipModel championship) {
    if (_isCalendarOpen) {
      return ScheduleGeneratorPanel(
        event: widget.event,
        saveOnly: true,
        generatesAfterSaving: _generatesAfterSavingCalendar,
        onSaved: _onCalendarSaved,
        onClose: _closeCalendar,
      );
    }
    final championName = _championName(championship);
    final sections = listChampionshipSections(championship);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (championName != null) ...[
          TonedNotice(tone: StatusTone.ok, icon: Icons.emoji_events_outlined, message: LocaleKeys.admin_championship_champion.tr(namedArgs: {'team': championName})),
          const SizedBox(height: AppSpacing.md),
        ],
        // La primera configuración la ofrece la tarjeta del siguiente paso; este botón es para cambiarla después.
        if (championship.structure != null && championship.scheduleConfigured) ...[
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: _notifier.isBusy ? null : () => _openCalendar(championship),
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(LocaleKeys.admin_championship_actions_configure_calendar.tr()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        ChampionshipFlowPanel(
          championship: championship,
          isBusy: _notifier.isBusy,
          onRunNext: _generateNext,
          onDrawGroups: _drawGroups,
          onSetupCalendar: () => _openCalendar(championship),
          onViewMatches: () => widget.onOpenMatchesToRecord?.call(),
        ),
        if (sections.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          UnderlineTabs(
            labels: [for (final section in sections) section.translationKey.tr()],
            selectedIndex: sections.indexOf(_notifier.activeSection ?? sections.first),
            onChanged: (index) => _notifier.pickSection(sections[index]),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(championship, _notifier.activeSection ?? sections.first),
        ],
      ],
    );
  }

  String? _championName(ChampionshipModel championship) {
    if (!championship.hasChampion) return null;
    return championship.teamName(championship.championTeamId) ?? LocaleKeys.admin_championship_champion_unknown.tr();
  }

  Widget _buildSection(ChampionshipModel championship, ChampionshipSection section) => switch (section) {
        ChampionshipSection.tables => ChampionshipTablesView(championship: championship),
        ChampionshipSection.bracket => ChampionshipBracketView(
            championship: championship,
            isBusy: _notifier.isBusy,
            onAdvancingTeamChosen: _chooseAdvancingTeam,
          ),
        ChampionshipSection.rounds => ChampionshipRoundsView(championship: championship),
      };
}
