import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_theme.dart';
import 'package:de_rebote/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:de_rebote/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:de_rebote/modules/admin/billing/domain/billing_requests.dart';
import 'package:de_rebote/modules/admin/billing/domain/manual_payment_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/payment_method.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_edit_rules.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_feature.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_limit_error_code.dart';
import 'package:de_rebote/modules/admin/billing/domain/plan_tier.dart';
import 'package:de_rebote/modules/admin/billing/domain/subscription_state.dart';
import 'package:de_rebote/modules/admin/billing/presentation/widgets/plan_activation_form.dart';
import 'package:de_rebote/modules/admin/billing/presentation/widgets/plan_edit_sheet.dart';
import 'package:de_rebote/modules/admin/billing/presentation/widgets/plan_offer_card.dart';

import '../../../support/real_translations.dart';

const String today = '2026-12-16';

OrganizationSubscriptionModel subscriptionOf({PlanTier plan = PlanTier.custom, int? customTeamLimit = 40}) =>
    OrganizationSubscriptionModel(
      organizationId: 'o1',
      organizationName: 'Federación',
      plan: plan,
      state: SubscriptionState.active,
      trialEndsAt: '2026-01-01T00:00:00',
      coveredUntil: '2026-12-31T00:00:00',
      graceEndsAt: '2027-01-03T00:00:00',
      customTeamLimit: customTeamLimit,
    );

const PlanOfferModel customOffer = PlanOfferModel(plan: PlanTier.custom);

void main() {
  setUpAll(initRealTranslations);

  group('planes nuevos', () {
    test('la app conoce todos los planes del backend, en orden', () {
      expect(
        PlanTier.values.map((tier) => tier.apiCode),
        ['FREE', 'BASIC', 'PRO', 'LEAGUE', 'NATIONAL', 'NATIONAL_PLUS', 'CUSTOM'],
      );
      expect(PlanTier.listed, PlanTier.values);
    });

    test('solo «A medida» es de pago sin precio de lista y pide los equipos', () {
      expect(PlanTier.custom.isPaid, isTrue);
      expect(PlanTier.custom.hasListPrice, isFalse);
      expect(PlanTier.free.hasListPrice, isFalse);
      expect(PlanTier.national.hasListPrice, isTrue);
      expect(PlanTier.values.where((tier) => tier.needsTeamLimit), [PlanTier.custom]);
    });

    test('el total de equipos es el primer límite y su rechazo tiene texto', () {
      expect(PlanFeature.values.first, PlanFeature.maxTeams);
      expect(PlanFeature.fromApi('MAX_TEAMS'), PlanFeature.maxTeams);
      expect(findPlanLimitErrorKey('PLAN_TOTAL_TEAMS_REACHED'), PlanLimitErrorCode.totalTeamsReached.translationKey);
    });

    test('un plan «A medida» y su organización se leen sin precio y con sus equipos', () {
      final offer = PlanOfferModel.fromJson({'plan': 'CUSTOM', 'price': null, 'limits': [], 'capabilities': []});
      expect(offer.price, isNull);

      final subscription = OrganizationSubscriptionModel.fromJson({
        'organizationId': 'o1',
        'organizationName': 'Federación',
        'plan': 'CUSTOM',
        'state': 'ACTIVE',
        'trialEndsAt': '2026-01-01T00:00:00',
        'coveredUntil': '2026-12-31T00:00:00',
        'graceEndsAt': '2027-01-03T00:00:00',
        'customTeamLimit': 750,
      });
      expect(subscription.customTeamLimit, 750);
    });

    test('editar «A medida» no envía precio, moneda, período ni plazos', () {
      final json = buildPlanUpdateRequest(buildPlanEditDraft(customOffer), PlanTier.custom).toJson();
      expect(json['priceCents'], isNull);
      expect(json['currency'], isNull);
      expect(json['periodDays'], isNull);
      expect(json['termDiscounts'], isNull);
    });
  });

  group('activar «A medida»', () {
    test('otro número de equipos permite conservar el último día; el mismo exige sumar días', () {
      final subscription = subscriptionOf();
      expect(getEarliestUntilDay(subscription, today, PlanTier.custom, teamLimit: 40), '2026-12-31');
      expect(getEarliestUntilDay(subscription, today, PlanTier.custom), '2026-12-31');
      expect(getEarliestUntilDay(subscription, today, PlanTier.custom, teamLimit: 60), '2026-12-30');
    });

    test('los equipos van de 1 a 100000', () {
      expect(isTeamLimitValid(null), isFalse);
      expect(isTeamLimitValid(0), isFalse);
      expect(isTeamLimitValid(1), isTrue);
      expect(isTeamLimitValid(100000), isTrue);
      expect(isTeamLimitValid(100001), isFalse);
    });

    test('los equipos solo viajan en «A medida»', () {
      ManualPaymentRequest requestOf(PlanTier plan) => buildManualPaymentRequest(
        plan: plan,
        method: ManualPaymentMethod.transfer,
        amount: 100,
        until: '2027-01-30',
        note: '',
        teamLimit: 750,
      );
      expect(requestOf(PlanTier.custom).toJson()['teamLimit'], 750);
      expect(requestOf(PlanTier.national).toJson().containsKey('teamLimit'), isFalse);
    });
  });

  group('pantallas', () {
    Future<void> pump(WidgetTester tester, Widget child) => pumpWithRealTranslations(
      tester,
      theme: AppTheme.light,
      home: (_) => Scaffold(body: SingleChildScrollView(child: child)),
    );

    Future<List<PendingBillingChange>> pumpForm(WidgetTester tester, PlanTier plan) async {
      final changes = <PendingBillingChange>[];
      await pump(
        tester,
        PlanActivationForm(
          subscription: subscriptionOf(),
          plan: plan,
          price: null,
          today: today,
          graceDays: 3,
          locale: 'es',
          isBusy: false,
          onSubmit: changes.add,
        ),
      );
      return changes;
    }

    Future<void> tapActivate(WidgetTester tester) async {
      final button = find.byType(FilledButton);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('«A medida» arranca con los equipos ya acordados y los envía', (tester) async {
      final changes = await pumpForm(tester, PlanTier.custom);
      final teams = find.widgetWithText(TextField, 'Equipos incluidos');

      expect(find.descendant(of: teams, matching: find.text('40')), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Monto recibido (USD)'), '250');
      await tapActivate(tester);

      final request = (changes.single as ActivatePlanChange).request;
      expect(request.teamLimit, 40);
      expect(request.amountCents, 25000);
    });

    testWidgets('sin equipos no se envía y se explica', (tester) async {
      final changes = await pumpForm(tester, PlanTier.custom);

      await tester.enterText(find.widgetWithText(TextField, 'Equipos incluidos'), '');
      await tester.enterText(find.widgetWithText(TextField, 'Monto recibido (USD)'), '250');
      await tapActivate(tester);

      expect(changes, isEmpty);
      expect(find.text('Escribe un número de equipos entre 1 y 100000.'), findsOneWidget);
    });

    testWidgets('los demás planes no piden equipos', (tester) async {
      await pumpForm(tester, PlanTier.national);

      expect(find.text('Equipos incluidos'), findsNothing);
    });

    testWidgets('la tarjeta de «A medida» no inventa un precio ni un «sin límite» de equipos', (tester) async {
      await pump(tester, const PlanOfferCard(offer: customOffer, locale: 'es'));

      expect(find.text('A medida'), findsOneWidget);
      expect(find.text('A cotizar'), findsOneWidget);
      expect(find.text('Gratis'), findsNothing);
      expect(find.text('A convenir'), findsOneWidget);
      expect(find.text('Un plan cotizado según el tamaño de tu organización.'), findsOneWidget);
    });

    testWidgets('editar «A medida» no ofrece precio ni el total de equipos', (tester) async {
      await pumpWithRealTranslations(
        tester,
        theme: AppTheme.light,
        home: (_) => Scaffold(body: PlanEditSheet(offer: customOffer, locale: 'es', onSave: (_) async {})),
      );

      expect(find.text('A cotizar'), findsOneWidget);
      expect(find.text('Precio por pago'), findsNothing);
      expect(find.text('Equipos en total'), findsNothing);
      expect(find.text('Equipos por evento'), findsOneWidget);
    });
  });
}
