import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';

/// Lo que el administrador puede hacerle a un partido desde su fila.
enum MatchRowAction {
  edit(Icons.edit_outlined, LocaleKeys.admin_event_matches_actions_edit),

  /// En lugar de «Editar» cuando el partido ya empezó: sus datos quedan fijos y solo cambia su estado.
  changeStatus(Icons.tune, LocaleKeys.admin_event_matches_actions_change_status),

  /// Los goles, tarjetas, faltas y cambios de un partido que se jugó: su cronología y el registro de uno más.
  events(Icons.format_list_numbered, LocaleKeys.admin_event_matches_actions_events),
  postpone(Icons.schedule, LocaleKeys.admin_event_matches_actions_postpone),
  suspend(Icons.block, LocaleKeys.admin_event_matches_actions_suspend),
  reschedule(Icons.event_repeat, LocaleKeys.admin_event_matches_actions_reschedule),
  delete(Icons.delete_outline, LocaleKeys.admin_event_matches_actions_delete);

  const MatchRowAction(this.icon, this.labelKey);

  final IconData icon;
  final String labelKey;

  /// Borrar destruye algo: se dibuja en rojo.
  bool get isDestructive => this == MatchRowAction.delete;
}
