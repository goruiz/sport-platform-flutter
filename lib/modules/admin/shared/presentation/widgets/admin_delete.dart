import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/shared/widgets/confirmation_dialog.dart';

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
