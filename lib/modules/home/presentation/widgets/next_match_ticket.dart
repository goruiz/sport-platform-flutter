import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/modules/matches/data/datasource/match_attendance_service.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/presentation/providers/match_attendance_notifier.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/attendance_block.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/ticket_card.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/shared/enums/summary_status.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';

/// La entrada del próximo partido del Inicio, con el bloque «¿Vas al partido?» si el jugador juega en él. Lee la asistencia
/// con el mismo `MatchAttendanceNotifier` del detalle del partido, así lo que se responde aquí se ve allá y al revés.
class NextMatchTicket extends StatefulWidget {
  final MatchModel match;
  final String homeName;
  final String awayName;
  final String eventName;
  final VoidCallback onOpen;

  const NextMatchTicket({
    super.key,
    required this.match,
    required this.homeName,
    required this.awayName,
    required this.eventName,
    required this.onOpen,
  });

  @override
  State<NextMatchTicket> createState() => _NextMatchTicketState();
}

class _NextMatchTicketState extends State<NextMatchTicket> {
  late MatchAttendanceNotifier _attendance;

  @override
  void initState() {
    super.initState();
    _attendance = _createNotifier();
  }

  MatchAttendanceNotifier _createNotifier() => MatchAttendanceNotifier(
        playersService: getIt<PlayersService>(),
        service: getIt<MatchAttendanceService>(),
        match: widget.match,
      )..load();

  @override
  void didUpdateWidget(NextMatchTicket oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Otro partido (el jugador cambió de equipo o se jugó el anterior): se lee su asistencia.
    if (oldWidget.match.id != widget.match.id) {
      _attendance.dispose();
      _attendance = _createNotifier();
    }
  }

  @override
  void dispose() {
    _attendance.dispose();
    super.dispose();
  }

  /// Guarda lo que el jugador responde (o quita su respuesta) y, si el backend lo rechaza, dice por qué.
  Future<void> _save(Future<String?> Function() save) async {
    final problemKey = await save();
    if (!mounted || problemKey == null) return;
    AppSnackbar.error(context, problemKey.tr());
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ListenableBuilder(
      listenable: _attendance,
      builder: (context, _) {
        final attendance = _attendance.attendance;
        final showsBlock = _attendance.status == SummaryStatus.ready && _attendance.isParticipant && attendance != null;
        return TicketCard(
          match: widget.match,
          homeName: widget.homeName,
          awayName: widget.awayName,
          eventName: widget.eventName.isEmpty ? null : widget.eventName,
          placeText: widget.match.location,
          onTap: widget.onOpen,
          footer: showsBlock
              ? AttendanceBlock(
                  attendance: attendance,
                  myTeamId: _attendance.myTeamId,
                  canAnswer: _attendance.canAnswer,
                  isSaving: _attendance.isSaving,
                  onAnswer: (status) => _save(() => _attendance.answer(status)),
                  onClearAnswer: () => _save(_attendance.clearAnswer),
                )
              : null,
        );
      },
    );
  }
}
