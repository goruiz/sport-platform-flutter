import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/shared/widgets/confirmation_dialog.dart';

/// Pregunta «¿eliminar «nombre»?» y devuelve true solo si la persona confirma. [warning] aclara lo que pasa con lo
/// relacionado (p. ej. «los partidos ya jugados se conservan»).
Future<bool> confirmDeletion(BuildContext context, {required String name, String? warning}) {
  final message = LocaleKeys.admin_common_confirm_delete_message.tr(namedArgs: {'name': name});
  return showConfirmationDialog(
    context,
    title: LocaleKeys.admin_common_confirm_delete_title.tr(),
    content: warning == null ? message : '$message\n\n$warning',
    confirmLabel: LocaleKeys.admin_common_delete.tr(),
    cancelLabel: LocaleKeys.admin_common_cancel.tr(),
  );
}
