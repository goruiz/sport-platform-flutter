import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_limit_error_code.dart';
import 'package:sport_platform/modules/admin/billing/presentation/plan_access_helpers.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';

/// El texto de un rechazo cuando la pantalla no tiene uno propio: sin conexión, el plan que no alcanza o ya no cubre lo que se
/// toca, sin permiso o el genérico [fallbackKey]. Lo del plan va antes que «sin permiso» porque un 403 puede ser de un bloqueo.
String describeFailure(AdminFailure failure, {required String fallbackKey}) {
  if (failure.isUnreachable) return LocaleKeys.admin_common_no_connection.tr();
  final planKey = findPlanLimitErrorKey(failure.messageCode);
  if (planKey != null) return planKey.tr();
  if (failure.isForbidden) return LocaleKeys.admin_common_forbidden.tr();
  return fallbackKey.tr();
}

/// Ejecuta una acción de gestión (guardar, borrar, cambiar un estado) y avisa del resultado con un aviso breve: [successMessage]
/// si sale bien y, si el backend la rechaza, [errorMessage] (el motivo propio de la pantalla) o el genérico. Devuelve true si
/// salió bien, para que la pantalla vuelva a leer o cierre la hoja. Un cambio que sale bien puede mover lo que el plan deja
/// bloqueado, así que también se lee el plan otra vez.
Future<bool> runAdminAction(
  BuildContext context,
  Future<void> Function() action, {
  required String successMessage,
  String Function(AdminFailure failure)? errorMessage,
  String errorFallbackKey = LocaleKeys.admin_common_save_error,
}) async {
  try {
    await action();
    refreshPlanAccess();
    if (context.mounted) AppSnackbar.success(context, successMessage);
    return true;
  } catch (error, stackTrace) {
    AppLogger.error('runAdminAction', error, stackTrace);
    final failure = AdminFailure.of(error);
    if (context.mounted) {
      AppSnackbar.error(context, errorMessage?.call(failure) ?? describeFailure(failure, fallbackKey: errorFallbackKey));
    }
    return false;
  }
}
