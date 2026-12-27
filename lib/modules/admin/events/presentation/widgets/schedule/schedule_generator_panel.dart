import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/modules/events/shared/data/models/event_model.dart';

/// El calendario automático de un evento: configura los días y horas de juego y genera (o regenera) los partidos. **Contrato
/// fijo** (lo usan la pestaña «Partidos» y la de «Campeonato»): quien lo implementa reemplaza el cuerpo de este archivo y
/// conserva el nombre y el constructor.
class ScheduleGeneratorPanel extends StatelessWidget {
  final EventModel event;

  /// Solo guarda la configuración (lo usa el campeonato, que es quien genera los partidos).
  final bool saveOnly;

  /// Tras guardar la configuración, genera los partidos en el mismo paso (la primera vez de un campeonato).
  final bool generatesAfterSaving;

  /// Avisa de que se guardó la configuración.
  final VoidCallback? onSaved;

  /// Avisa de que se generaron o regeneraron partidos (para que la lista los relea).
  final VoidCallback? onGenerated;

  /// Pide cerrar el panel.
  final VoidCallback? onClose;

  const ScheduleGeneratorPanel({
    super.key,
    required this.event,
    this.saveOnly = false,
    this.generatesAfterSaving = false,
    this.onSaved,
    this.onGenerated,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
