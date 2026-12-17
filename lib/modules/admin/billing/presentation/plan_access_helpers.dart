import 'dart:async';

import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/modules/admin/billing/data/providers/plan_access_notifier.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_capability.dart';

/// Pide leer el plan otra vez después de un cambio que puede mover lo que está bloqueado (crear o borrar un evento, un
/// complejo o un administrador), para que el aviso de arriba se ponga al día sin salir de la pantalla. No hace nada si la app
/// todavía no tiene el plan registrado.
void refreshPlanAccess() {
  if (getIt.isRegistered<PlanAccessNotifier>()) unawaited(getIt<PlanAccessNotifier>().refresh());
}

/// Si el plan de quien está en sesión incluye [capability]. Hasta saberlo (o sin plan registrado) se ofrece todo: quien
/// rechaza de verdad es el backend.
bool planIncludes(PlanCapability capability) => !getIt.isRegistered<PlanAccessNotifier>() || getIt<PlanAccessNotifier>().includes(capability);
