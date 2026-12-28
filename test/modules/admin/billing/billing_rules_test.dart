import 'package:flutter_test/flutter_test.dart';
import 'package:de_rebote/modules/admin/billing/data/models/my_subscription_model.dart';
import 'package:de_rebote/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:de_rebote/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:de_rebote/modules/admin/billing/data/models/plan_price_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_term.dart';
import 'package:de_rebote/modules/admin/billing/domain/local_date_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/manual_payment_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/money_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/payment_method.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_capability.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_edit_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_feature.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_usage_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_expiry_kind.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_expiry_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_filter.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_list_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_state.dart';
import 'package:de_rebote/modules/admin/billing/domain/term_price_rules.dart';

OrganizationSubscriptionModel subscriptionOf(
  String name, {
  PlanTier plan = PlanTier.pro,
  SubscriptionState state = SubscriptionState.active,
  String coveredUntil = '2026-12-31T00:00:00',
}) => OrganizationSubscriptionModel(
  organizationId: name,
  organizationName: name,
  plan: plan,
  state: state,
  trialEndsAt: '2026-01-01T00:00:00',
  coveredUntil: coveredUntil,
  graceEndsAt: coveredUntil,
);

const PlanPriceModel proPrice = PlanPriceModel(
  amountCents: 1500,
  currency: 'USD',
  periodDays: 30,
  termPrices: [TermPriceModel(term: BillingTerm.quarterly, months: 3, amountCents: 4100, discountPercent: 8)],
);

void main() {
  group('fechas sin zona', () {
    test('sumar días cruza el fin de mes y de año', () {
      expect(addDaysToLocalDate('2026-12-31', 1), '2027-01-01');
      expect(addDaysToLocalDate('2026-03-01', -1), '2026-02-28');
    });

    test('sumar meses recorta al último día del mes más corto', () {
      expect(addMonthsToLocalDate('2026-01-31', 1), '2026-02-28');
      expect(addMonthsToLocalDate('2026-11-15', 3), '2027-02-15');
    });

    test('cuenta los días entre dos fechas con signo', () {
      expect(countDaysBetween('2026-12-16', '2026-12-21'), 5);
      expect(countDaysBetween('2026-12-16', '2026-12-10'), -6);
    });
  });

  group('dinero', () {
    test('ida y vuelta entre unidades y centavos sin el 15.499999', () {
      expect(toCents(15.5), 1550);
      expect(toCents(19.99), 1999);
      expect(fromCents(1550), 15.5);
    });

    test('lee montos con punto o coma y rechaza el texto', () {
      expect(parseAmount(' 12,5 '), 12.5);
      expect(parseAmount('8.25'), 8.25);
      expect(parseAmount('abc'), isNull);
    });
  });

  group('último día cubierto', () {
    test('una medianoche cierra el día anterior', () {
      expect(getLastCoveredDay('2026-12-31T00:00:00'), '2026-12-30');
      expect(getLastCoveredDay('2026-12-31T00:00'), '2026-12-30');
    });

    test('una hora distinta de medianoche es del mismo día', () {
      expect(getLastCoveredDay('2026-12-31T18:30:00'), '2026-12-31');
    });

    test('un plan fijado a mano o vencido no tiene día cubierto', () {
      final forced = subscriptionOf('A', state: SubscriptionState.forcedPro);
      final lapsed = subscriptionOf('B', coveredUntil: '2026-01-10T00:00:00');
      expect(getCoveredLastDay(forced, '2026-06-01'), isNull);
      expect(getCoveredLastDay(lapsed, '2026-06-01'), isNull);
    });
  });

  group('vencimiento', () {
    test('avisa desde 7 días y no antes', () {
      final soon = buildExpiryView(subscriptionOf('A', coveredUntil: '2026-12-24T00:00:00'), '2026-12-16');
      final later = buildExpiryView(subscriptionOf('A', coveredUntil: '2026-12-25T00:00:00'), '2026-12-16');
      expect(soon.daysLeft, 7);
      expect(soon.kind, SubscriptionExpiryKind.expiringSoon);
      expect(later.daysLeft, 8);
      expect(later.kind, SubscriptionExpiryKind.upcoming);
    });

    test('en gracia y plan fijado a mano tienen su propio tipo', () {
      expect(buildExpiryView(subscriptionOf('A', state: SubscriptionState.grace), '2026-12-16').kind, SubscriptionExpiryKind.grace);
      expect(buildExpiryView(subscriptionOf('A', state: SubscriptionState.forcedPro), '2026-12-16').kind, SubscriptionExpiryKind.noEndDate);
      expect(buildExpiryView(subscriptionOf('A', state: SubscriptionState.forcedFree), '2026-12-16').kind, SubscriptionExpiryKind.none);
    });

    test('solo se persigue lo que vence pronto o está en gracia', () {
      final grace = buildExpiryView(subscriptionOf('A', state: SubscriptionState.grace), '2026-12-16');
      final far = buildExpiryView(subscriptionOf('A', coveredUntil: '2027-06-01T00:00:00'), '2026-12-16');
      expect(needsFollowUp(grace), isTrue);
      expect(needsFollowUp(far), isFalse);
    });
  });

  group('plazos con precio propio', () {
    test('un plazo sin oferta cuesta el precio habitual por sus meses', () {
      expect(getTermAmountCents(proPrice, BillingTerm.quarterly), 4100);
      expect(getTermAmountCents(proPrice, BillingTerm.annual), 1500 * 12);
    });

    test('un plazo sin precio propio no tiene descuento que mostrar', () {
      expect(getTermDiscountPercent(proPrice, BillingTerm.annual), isNull);
    });
  });

  group('lista de organizaciones', () {
    final rows = [
      for (final subscription in [
        subscriptionOf('Zeta Club', plan: PlanTier.free, state: SubscriptionState.free),
        subscriptionOf('Árbol FC', coveredUntil: '2026-12-20T00:00:00'),
        subscriptionOf('Liga Norte', plan: PlanTier.league, coveredUntil: '2027-05-01T00:00:00'),
        subscriptionOf('Beta', state: SubscriptionState.grace, coveredUntil: '2026-12-14T00:00:00'),
      ])
        buildSubscriptionRow(subscription, '2026-12-16'),
    ];

    test('busca sin tildes ni mayúsculas y exige todas las palabras', () {
      final found = filterSubscriptionRows(rows, query: 'arbol', filter: SubscriptionFilter.all);
      expect(found.map((row) => row.subscription.organizationName), ['Árbol FC']);
      expect(filterSubscriptionRows(rows, query: 'liga club', filter: SubscriptionFilter.all), isEmpty);
    });

    test('filtra por plan y por seguimiento', () {
      expect(filterSubscriptionRows(rows, query: '', filter: SubscriptionFilter.league).length, 1);
      final followUp = filterSubscriptionRows(rows, query: '', filter: SubscriptionFilter.expiringSoon);
      expect(followUp.map((row) => row.subscription.organizationName).toSet(), {'Árbol FC', 'Beta'});
    });

    test('ordena por nombre y, en seguimiento, por quien termina antes', () {
      final byName = sortSubscriptionRows(rows, SubscriptionFilter.all);
      expect(byName.map((row) => row.subscription.organizationName), ['Árbol FC', 'Beta', 'Liga Norte', 'Zeta Club']);
      final followUp = sortSubscriptionRows(filterSubscriptionRows(rows, query: '', filter: SubscriptionFilter.expiringSoon), SubscriptionFilter.expiringSoon);
      expect(followUp.first.subscription.organizationName, 'Beta');
    });

    test('cuenta cada ficha sobre todas las filas', () {
      final counts = countByFilter(rows);
      expect(counts[SubscriptionFilter.all], 4);
      expect(counts[SubscriptionFilter.free], 1);
      expect(counts[SubscriptionFilter.pro], 2);
      expect(counts[SubscriptionFilter.expiringSoon], 2);
    });
  });

  group('activar un plan a mano', () {
    final covered = subscriptionOf('A', coveredUntil: '2026-12-31T00:00:00');
    const today = '2026-12-16';

    test('renovar el mismo plan exige sumar días a lo cubierto', () {
      expect(getEarliestUntilDay(covered, today, PlanTier.pro), '2026-12-31');
    });

    test('cambiar de plan puede conservar el último día', () {
      expect(getEarliestUntilDay(covered, today, PlanTier.league), '2026-12-30');
    });

    test('sin cobertura el mínimo es hoy y el máximo son dos años', () {
      final free = subscriptionOf('B', plan: PlanTier.free, state: SubscriptionState.free, coveredUntil: '2026-01-10T00:00:00');
      expect(getEarliestUntilDay(free, today, PlanTier.pro), today);
      expect(getLatestUntilDay(today), addDaysToLocalDate(today, 732));
    });

    test('el atajo mensual suma los días del plan al último día cubierto', () {
      final suggestion = suggestPayment(covered, today, proPrice, null);
      expect(suggestion.until, '2027-01-29');
      expect(suggestion.amount, 15);
    });

    test('el atajo trimestral suma tres meses de calendario al precio del plazo', () {
      final suggestion = suggestPayment(covered, today, proPrice, BillingTerm.quarterly);
      expect(suggestion.until, '2027-03-30');
      expect(suggestion.amount, 41);
    });

    test('una cortesía viaja con monto 0 y sin nota vacía', () {
      final request = buildManualPaymentRequest(plan: PlanTier.pro, method: ManualPaymentMethod.courtesy, amount: 99, until: '2027-01-10', note: '  ');
      expect(request.amountCents, 0);
      expect(request.note, isNull);
      expect(request.toJson()['method'], 'COURTESY');
    });

    test('una transferencia manda el monto en centavos y la nota recortada', () {
      final request = buildManualPaymentRequest(plan: PlanTier.basic, method: ManualPaymentMethod.transfer, amount: 8, until: '2027-01-10', note: ' Comprobante 55 ');
      expect(request.amountCents, 800);
      expect(request.note, 'Comprobante 55');
    });

    test('valida el monto y el día elegido', () {
      expect(isPaymentAmountValid(null), isFalse);
      expect(isPaymentAmountValid(0), isFalse);
      expect(isPaymentAmountValid(10), isTrue);
      expect(isUntilDayValid('2027-01-01', earliest: '2026-12-31', latest: '2028-12-31'), isTrue);
      expect(isUntilDayValid('2026-12-30', earliest: '2026-12-31', latest: '2028-12-31'), isFalse);
    });
  });

  group('editar un plan', () {
    const offer = PlanOfferModel(
      plan: PlanTier.pro,
      name: 'Pro+',
      limits: [PlanLimitModel(feature: PlanFeature.maxActiveEvents, value: 10)],
      capabilities: [PlanCapability.exportReports],
      price: proPrice,
    );

    test('el borrador refleja lo que ya tiene el plan', () {
      final draft = buildPlanEditDraft(offer);
      expect(draft.price, 15);
      expect(draft.termDiscounts[BillingTerm.quarterly], 8);
      expect(draft.limits, {PlanFeature.maxActiveEvents: 10});
      expect(draft.capabilities, {PlanCapability.exportReports});
    });

    test('solo viaja lo activado y el texto vacío va como null', () {
      final draft = PlanEditDraft(
        name: '  ',
        description: 'Todo incluido',
        price: 20,
        currency: 'usd',
        periodDays: 30,
        termDiscounts: const {BillingTerm.annual: 20},
        limits: const {PlanFeature.maxTeamsPerEvent: 32},
        capabilities: const {PlanCapability.advancedFormats},
      );
      final json = buildPlanUpdateRequest(draft, PlanTier.pro).toJson();
      expect(json['name'], isNull);
      expect(json['description'], 'Todo incluido');
      expect(json['priceCents'], 2000);
      expect(json['currency'], 'USD');
      expect(json['termDiscounts'], [
        {'term': 'ANNUAL', 'discountPercent': 20},
      ]);
      expect(json['limits'], [
        {'feature': 'MAX_TEAMS_PER_EVENT', 'value': 32},
      ]);
      expect(json['capabilities'], ['ADVANCED_FORMATS']);
    });

    test('el plan Gratis no envía precio, moneda, período ni plazos', () {
      final draft = PlanEditDraft(
        name: '',
        description: '',
        price: 5,
        currency: 'USD',
        periodDays: 30,
        termDiscounts: const {BillingTerm.annual: 50},
        limits: const {},
        capabilities: const {},
      );
      final json = buildPlanUpdateRequest(draft, PlanTier.free).toJson();
      expect(json['priceCents'], isNull);
      expect(json['currency'], isNull);
      expect(json['periodDays'], isNull);
      expect(json['termDiscounts'], isNull);
    });

    test('valida moneda, precio, período y límite', () {
      expect(isPlanCurrencyValid('USD'), isTrue);
      expect(isPlanCurrencyValid('US'), isFalse);
      expect(isPlanPriceValid(0), isFalse);
      expect(isPlanPriceValid(9.99), isTrue);
      expect(isPlanPeriodValid(367), isFalse);
      expect(isPlanPeriodValid(366), isTrue);
      expect(isPlanLimitValid(0), isFalse);
      expect(isPlanLimitValid(100000), isTrue);
      expect(isPlanLimitValid(100001), isFalse);
    });
  });

  group('precio con descuento', () {
    test('aplica el descuento a los meses del plazo y lo baja a un importe terminado en .99', () {
      expect(getDiscountedTermCents(monthlyAmountCents: 799, months: 12, discountPercent: 20), 7599);
      expect(getDiscountedTermCents(monthlyAmountCents: 1499, months: 3, discountPercent: 10), 3999);
      expect(getDiscountedTermCents(monthlyAmountCents: 1999, months: 12, discountPercent: 20), 19099);
    });

    test('se muestra el descuento escrito, aunque el precio en .99 ahorre un poco más', () {
      const price = PlanPriceModel(
        amountCents: 799,
        currency: 'USD',
        periodDays: 30,
        termPrices: [TermPriceModel(term: BillingTerm.quarterly, months: 3, amountCents: 2099, discountPercent: 10)],
      );
      expect(getTermDiscountPercent(price, BillingTerm.quarterly), 10);
    });
  });

  group('uso del plan', () {
    test('cada límite sale en orden y uno que el backend no menciona cuenta como sin usar', () {
      const subscription = MySubscriptionModel(
        plan: PlanTier.basic,
        state: SubscriptionState.active,
        trialEndsAt: '2026-01-01T00:00:00',
        coveredUntil: '2026-12-31T00:00:00',
        graceEndsAt: '2027-01-03T00:00:00',
        daysLeft: 15,
        usage: [PlanUsageModel(feature: PlanFeature.maxActiveEvents, used: 4, limit: 3, lockedCount: 1)],
      );
      final lines = buildPlanUsageLines(subscription);
      expect(lines.map((line) => line.feature), PlanFeature.values);
      final events = lines.firstWhere((line) => line.feature == PlanFeature.maxActiveEvents);
      expect(events.usedFraction, 1);
      expect(events.hasLockedItems, isTrue);
      expect(lines.last.used, 0);
      expect(lines.last.usedFraction, isNull);
    });
  });

  group('modelos', () {
    test('un plan lee su precio, sus plazos y descarta límites y plazos que no conoce', () {
      final offer = PlanOfferModel.fromJson({
        'plan': 'PRO',
        'name': null,
        'limits': [
          {'feature': 'MAX_ACTIVE_EVENTS', 'value': 10},
          {'feature': 'FUTURE_LIMIT', 'value': 1},
        ],
        'capabilities': ['EXPORT_REPORTS', 'FUTURE_CAPABILITY'],
        'price': {
          'amountCents': 1500,
          'currency': 'USD',
          'periodDays': 30,
          'termPrices': [
            {'term': 'ANNUAL', 'months': 12, 'amountCents': 15000, 'discountPercent': 16},
            {'term': 'DECADE', 'months': 120, 'amountCents': 1, 'discountPercent': 1},
          ],
        },
      });
      expect(offer.plan, PlanTier.pro);
      expect(offer.limitOf(PlanFeature.maxActiveEvents), 10);
      expect(offer.limits.length, 1);
      expect(offer.capabilities, [PlanCapability.exportReports]);
      expect(offer.price!.termPrices.single.term, BillingTerm.annual);
    });

    test('el catálogo reemplaza solo el plan editado', () {
      const catalog = PlansCatalogModel(
        trialMonths: 0,
        graceDays: 3,
        plans: [PlanOfferModel(plan: PlanTier.free), PlanOfferModel(plan: PlanTier.pro)],
      );
      final updated = catalog.replacing(const PlanOfferModel(plan: PlanTier.pro, name: 'Nuevo'));
      expect(updated.offerOf(PlanTier.pro)!.name, 'Nuevo');
      expect(updated.offerOf(PlanTier.free)!.name, isNull);
      expect(updated.graceDays, 3);
    });

    test('una suscripción de organización lee su plan, su estado y su nota', () {
      final model = OrganizationSubscriptionModel.fromJson({
        'organizationId': 'o1',
        'organizationName': 'Liga',
        'plan': 'LEAGUE',
        'state': 'FORCED_PRO',
        'trialEndsAt': '2026-01-01T00:00:00',
        'coveredUntil': '2026-12-31T00:00:00',
        'graceEndsAt': '2027-01-03T00:00:00',
        'overrideNote': 'Acuerdo',
        'lastPaidAt': '2026-12-01T10:00:00',
      });
      expect(model.plan, PlanTier.league);
      expect(model.state.isForcedByHand, isTrue);
      expect(model.overrideNote, 'Acuerdo');
      expect(model.lastPaidAt, DateTime(2026, 12, 1, 10));
    });
  });
}
