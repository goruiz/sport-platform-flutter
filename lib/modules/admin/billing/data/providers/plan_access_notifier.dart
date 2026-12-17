import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/billing/data/datasource/billing_service.dart';
import 'package:sport_platform/modules/admin/billing/data/models/my_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_capability.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_feature.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_state.dart';

/// Qué incluye el plan de la organización de quien está en sesión y qué deja bloqueado, para que cada pantalla ofrezca solo lo
/// que el plan permite y avise de lo que ya no cubre. Quien rechaza de verdad es el backend: esto solo evita ofrecer lo que
/// va a rechazar. Mientras no se sabe el plan, si no se pudo leer, y para el propietario (que no tiene plan), se ofrece todo y
/// no se avisa de nada.
///
/// Vive en GetIt: se lee una vez por sesión y se vuelve a leer cuando una pantalla lo pide ([refresh]).
class PlanAccessNotifier extends ChangeNotifier {
  final BillingService _service;

  PlanAccessNotifier({BillingService? service}) : _service = service ?? BillingService();

  /// Null mientras no se sabe.
  MySubscriptionModel? _plan;

  /// Cada lectura que empieza invalida a la anterior: una respuesta lenta nunca pisa a una más nueva.
  int _readCount = 0;

  /// Cuántos elementos están fuera de los límites del plan: bloqueados hasta que el plan los cubra otra vez o se borren.
  int get lockedItemsCount => (_plan?.usage ?? const []).fold(0, (total, entry) => total + entry.lockedCount);

  /// El administrador en sesión está fuera del límite del plan: puede mirarlo todo y no cambiar nada.
  bool get isCallerLocked => _plan?.callerLocked ?? false;

  /// El plan terminó y solo lo sostienen los días de gracia.
  bool get isInGrace => _plan?.state == SubscriptionState.grace;

  /// Cuándo acaba la gracia (`LocalDateTime` sin zona), o null si no se sabe.
  String? get graceEndsAt => _plan?.graceEndsAt;

  /// Si el plan incluye [capability]. Permisivo hasta saberlo, y siempre para quien no tiene plan.
  bool includes(PlanCapability capability) {
    if (!_hasPlan) return true;
    final plan = _plan;
    return plan == null || plan.capabilities.contains(capability);
  }

  /// Cuántos elementos de un límite están bloqueados (0 mientras no se sabe el plan).
  int lockedCountOf(PlanFeature feature) => _plan?.usageOf(feature)?.lockedCount ?? 0;

  /// Lee el plan otra vez (el propietario pudo cambiarlo, o se borró algo bloqueado). Mientras llega, conserva lo último que
  /// se sabía.
  Future<void> refresh() async {
    if (!_hasPlan) return;
    final read = ++_readCount;
    try {
      final plan = await _service.getMySubscription();
      if (read != _readCount) return;
      _plan = plan;
      notifyListeners();
    } catch (error) {
      AppLogger.warning('PlanAccessNotifier.refresh', error);
    }
  }

  /// El propietario de la plataforma no tiene plan, y una cuenta sin organización tampoco.
  bool get _hasPlan {
    final user = UserSession.current;
    return user != null && !user.isPlatformOwner && user.organizationId != null;
  }
}
