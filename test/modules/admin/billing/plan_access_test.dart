import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_platform/core/models/user_entity.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/modules/admin/billing/data/datasource/billing_service.dart';
import 'package:sport_platform/modules/admin/billing/data/models/my_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/data/providers/plan_access_notifier.dart';
import 'package:sport_platform/modules/admin/billing/domain/advanced_format_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_capability.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_feature.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_limit_error_code.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_notice_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_tier.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_state.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_registration.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_format_structure.dart';

/// Un servicio de planes que no sale a la red: responde el plan que el test le dé, o falla.
class _FakeBillingService extends BillingService {
  MySubscriptionModel? plan;
  int reads = 0;

  @override
  Future<MySubscriptionModel> getMySubscription() async {
    reads++;
    final current = plan;
    if (current == null) throw StateError('sin conexión');
    return current;
  }
}

MySubscriptionModel _planOf({
  SubscriptionState state = SubscriptionState.active,
  List<PlanCapability> capabilities = const [],
  List<PlanUsageModel> usage = const [],
  bool callerLocked = false,
}) => MySubscriptionModel(
  plan: PlanTier.basic,
  state: state,
  trialEndsAt: '2026-01-01T00:00:00',
  coveredUntil: '2026-12-31T00:00:00',
  graceEndsAt: '2027-01-03T00:00:00',
  daysLeft: 10,
  capabilities: capabilities,
  usage: usage,
  callerLocked: callerLocked,
);

Future<void> _signIn({bool isPlatformOwner = false, String? organizationId = 'org-1'}) =>
    UserSession.update(UserEntity(id: 'u1', isAdmin: true, isPlatformOwner: isPlatformOwner, organizationId: organizationId));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('qué aviso del plan toca mostrar', () {
    test('sin nada fuera del plan no hay aviso', () {
      expect(pickPlanNotice(isCallerLocked: false, lockedItemsCount: 0, isInGrace: false), isNull);
    });

    test('gana el más urgente: la cuenta bloqueada, luego lo bloqueado y por último la gracia', () {
      expect(pickPlanNotice(isCallerLocked: true, lockedItemsCount: 3, isInGrace: true), PlanNoticeKind.accountLocked);
      expect(pickPlanNotice(isCallerLocked: false, lockedItemsCount: 3, isInGrace: true), PlanNoticeKind.itemsLocked);
      expect(pickPlanNotice(isCallerLocked: false, lockedItemsCount: 0, isInGrace: true), PlanNoticeKind.grace);
    });
  });

  group('códigos de límite y bloqueo del plan', () {
    test('cada código que dice el backend tiene su texto', () {
      for (final code in [...PlanLimitErrorCode.values.map((c) => c.apiCode), ...PlanLockErrorCode.values.map((c) => c.apiCode)]) {
        expect(findPlanLimitErrorKey(code), isNotNull, reason: code);
      }
    });

    test('un mensaje que no es del plan no se confunde con uno', () {
      expect(findPlanLimitErrorKey('IN_USE'), isNull);
      expect(findPlanLimitErrorKey(null), isNull);
    });

    test('un rechazo con el código en el mensaje lo encuentra aunque sea un 403', () {
      const failure = AdminFailure(statusCode: 403, messageCode: 'PLAN_ADMIN_LOCKED', fieldCodes: {});
      expect(findPlanLimitErrorKey(failure.messageCode), PlanLockErrorCode.adminLocked.translationKey);
    });
  });

  group('formatos avanzados', () {
    test('liga y eliminación directa los puede usar todo plan; las demás estructuras piden los formatos avanzados', () {
      expect(isAdvancedFormatStructure(EventFormatStructure.roundRobin), isFalse);
      expect(isAdvancedFormatStructure(EventFormatStructure.knockout), isFalse);
      for (final structure in EventFormatStructure.values.where((s) => s != EventFormatStructure.roundRobin && s != EventFormatStructure.knockout)) {
        expect(isAdvancedFormatStructure(structure), isTrue, reason: structure.apiValue);
      }
    });

    test('un formato sin reglas nunca los necesita', () {
      expect(isAdvancedFormatStructure(null), isFalse);
    });
  });

  group('lo bloqueado que dice el backend', () {
    test('un evento, un complejo, un administrador y un equipo inscrito leen su marca', () {
      expect(ComplexModel.fromJson({'id': 'c', 'name': 'C', 'lockedByPlan': true}).isLockedByPlan, isTrue);
      expect(ComplexModel.fromJson({'id': 'c', 'name': 'C'}).isLockedByPlan, isFalse);
      expect(AdminUserModel.fromJson({'id': 'u', 'email': 'a@b.c', 'lockedByPlan': true}).isLockedByPlan, isTrue);
      expect(EventRegistration.fromJson({'id': 'r', 'teamId': 't', 'eventId': 'e', 'lockedByPlan': true}).isLockedByPlan, isTrue);
    });

    test('suspender a un administrador bloqueado no le quita el bloqueo', () {
      final user = AdminUserModel.fromJson({'id': 'u', 'email': 'a@b.c', 'lockedByPlan': true});
      expect(user.withSuspendedAt(DateTime(2026, 12, 1)).isLockedByPlan, isTrue);
    });
  });

  group('PlanAccessNotifier', () {
    test('mientras no sabe el plan ofrece todo y no avisa de nada', () async {
      await _signIn();
      final notifier = PlanAccessNotifier(service: _FakeBillingService());

      expect(notifier.includes(PlanCapability.advancedFormats), isTrue);
      expect(notifier.lockedItemsCount, 0);
      expect(notifier.isCallerLocked, isFalse);
      expect(notifier.isInGrace, isFalse);
    });

    test('con el plan leído solo ofrece lo que incluye y suma lo bloqueado de todos los límites', () async {
      await _signIn();
      final service = _FakeBillingService()
        ..plan = _planOf(
          capabilities: [PlanCapability.exportReports],
          usage: const [
            PlanUsageModel(feature: PlanFeature.maxActiveEvents, used: 5, limit: 3, lockedCount: 2),
            PlanUsageModel(feature: PlanFeature.maxSportComplexes, used: 2, limit: 1, lockedCount: 1),
          ],
          callerLocked: true,
        );
      final notifier = PlanAccessNotifier(service: service);

      await notifier.refresh();

      expect(notifier.includes(PlanCapability.advancedFormats), isFalse);
      expect(notifier.includes(PlanCapability.exportReports), isTrue);
      expect(notifier.lockedItemsCount, 3);
      expect(notifier.lockedCountOf(PlanFeature.maxActiveEvents), 2);
      expect(notifier.lockedCountOf(PlanFeature.maxAdministrators), 0);
      expect(notifier.isCallerLocked, isTrue);
    });

    test('un plan en gracia lo dice y conserva cuándo acaba', () async {
      await _signIn();
      final service = _FakeBillingService()..plan = _planOf(state: SubscriptionState.grace);
      final notifier = PlanAccessNotifier(service: service);

      await notifier.refresh();

      expect(notifier.isInGrace, isTrue);
      expect(notifier.graceEndsAt, '2027-01-03T00:00:00');
    });

    test('el propietario de la plataforma no tiene plan: todo se ofrece y ni se pregunta', () async {
      await _signIn(isPlatformOwner: true, organizationId: null);
      final service = _FakeBillingService()..plan = _planOf();
      final notifier = PlanAccessNotifier(service: service);

      await notifier.refresh();

      expect(service.reads, 0);
      expect(notifier.includes(PlanCapability.advancedFormats), isTrue);
    });

    test('una lectura fallida no borra lo que ya se sabía', () async {
      await _signIn();
      final service = _FakeBillingService()..plan = _planOf(capabilities: [PlanCapability.advancedFormats]);
      final notifier = PlanAccessNotifier(service: service);
      await notifier.refresh();

      service.plan = null;
      await notifier.refresh();

      expect(notifier.includes(PlanCapability.advancedFormats), isTrue);
      expect(notifier.includes(PlanCapability.exportReports), isFalse);
    });

    test('avisa a quien lo escucha cuando llega el plan', () async {
      await _signIn();
      final service = _FakeBillingService()..plan = _planOf();
      final notifier = PlanAccessNotifier(service: service);
      var notifications = 0;
      notifier.addListener(() => notifications++);

      await notifier.refresh();

      expect(notifications, 1);
    });
  });
}
