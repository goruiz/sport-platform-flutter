import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/billing/data/models/my_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_usage_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_expiry_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_state.dart';
import 'package:sport_platform/modules/admin/billing/presentation/billing_wording.dart';
import 'package:sport_platform/modules/admin/billing/presentation/providers/my_plan_notifier.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/billing_notice.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/payments_list.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_offer_card.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_usage_list.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// «Mi plan» (`/my-plan`): lo que ve quien contrata. Su plan y hasta cuándo lo tiene, cómo pagar al propietario, cuánto usa de
/// cada límite, qué incluye cada plan y sus pagos. Es solo lectura: el plan lo activa el propietario cuando recibe el pago.
class MyPlanPage extends StatefulWidget {
  final MenuItemModel item;

  const MyPlanPage({super.key, required this.item});

  @override
  State<MyPlanPage> createState() => _MyPlanPageState();
}

class _MyPlanPageState extends State<MyPlanPage> {
  final _notifier = MyPlanNotifier();

  @override
  void initState() {
    super.initState();
    _notifier.load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.languageCode;
    return AdminScreen(
      item: widget.item,
      showsPlanNoticeLink: false,
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (_, _) => AdminAsyncBody(
          isLoading: _notifier.isLoading,
          errorMessage: _notifier.errorKey?.tr(),
          onRetry: _notifier.load,
          isEmpty: false,
          emptyState: const SizedBox.shrink(),
          child: _buildContent(locale),
        ),
      ),
    );
  }

  Widget _buildContent(String locale) {
    final subscription = _notifier.subscription;
    if (subscription == null) return const SizedBox.shrink();
    final catalog = _notifier.catalog;
    return RefreshIndicator(
      onRefresh: _notifier.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.listBottom),
        children: [
          _buildCurrentPlan(subscription, locale),
          const SizedBox(height: AppSpacing.md),
          _buildHowToPay(subscription),
          if (subscription.usage.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            PlanUsageList(lines: buildPlanUsageLines(subscription)),
          ],
          if (catalog != null) ..._buildCatalog(catalog, subscription, locale),
          const SizedBox(height: AppSpacing.xl),
          _sectionTitle(LocaleKeys.admin_billing_my_plan_payments_title.tr()),
          PaymentsList(
            page: _notifier.payments,
            isLoading: _notifier.isLoadingPayments,
            failed: _notifier.paymentsFailed,
            failureMessage: LocaleKeys.admin_common_load_error.tr(),
            emptyMessage: LocaleKeys.admin_billing_my_plan_payments_empty.tr(),
            locale: locale,
            onRetry: () => _notifier.loadPayments(_notifier.paymentsPageIndex),
            onPrevious: () => _notifier.loadPayments(_notifier.paymentsPageIndex - 1),
            onNext: () => _notifier.loadPayments(_notifier.paymentsPageIndex + 1),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPlan(MySubscriptionModel subscription, String locale) {
    final palette = context.palette;
    final coveredLastDay = formatLocalDate(getLastCoveredDay(subscription.coveredUntil), locale);
    final isPaid = subscription.plan.isPaid;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.admin_billing_my_plan_current_plan.tr(), style: AppTextStyles.overline.copyWith(color: palette.ink3)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              StatusPill(label: subscription.plan.translationKey.tr(), tone: subscription.plan.tone),
              StatusPill(label: subscription.state.translationKey.tr(), tone: subscription.state.tone),
            ],
          ),
          if (isPaid) ...[
            const SizedBox(height: AppSpacing.md),
            _fact(LocaleKeys.admin_billing_my_plan_covered_until.tr(), coveredLastDay, palette),
            if (!subscription.state.isForcedByHand)
              _fact(
                LocaleKeys.admin_billing_my_plan_days_left.tr(),
                describeDuration(subscription.daysLeft < 0 ? 0 : subscription.daysLeft, DurationUnit.day),
                palette,
              ),
          ],
          ..._notices(subscription, coveredLastDay, locale),
        ],
      ),
    );
  }

  /// Los avisos de la situación del plan: prueba gratis, gracia o plan fijado a mano.
  List<Widget> _notices(MySubscriptionModel subscription, String coveredLastDay, String locale) {
    final notice = switch (subscription.state) {
      SubscriptionState.trial => (LocaleKeys.admin_billing_my_plan_trial_notice.tr(namedArgs: {'date': coveredLastDay}), StatusTone.info),
      SubscriptionState.grace => (
        LocaleKeys.admin_billing_my_plan_grace_notice.tr(namedArgs: {'date': formatLocalDate(subscription.graceEndsAt.split('T').first, locale)}),
        StatusTone.warn,
      ),
      SubscriptionState.forcedPro || SubscriptionState.forcedFree => (LocaleKeys.admin_billing_my_plan_forced_hint.tr(), StatusTone.info),
      _ => null,
    };
    final hint = subscription.plan.isPaid && !subscription.state.isForcedByHand ? LocaleKeys.admin_billing_my_plan_renewal_hint.tr() : null;
    return [
      if (notice != null) ...[const SizedBox(height: AppSpacing.md), BillingNotice(message: notice.$1, tone: notice.$2)],
      if (hint != null) ...[
        const SizedBox(height: AppSpacing.md),
        Text(hint, style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
      ],
    ];
  }

  Widget _buildHowToPay(MySubscriptionModel subscription) {
    final palette = context.palette;
    final instructions = subscription.paymentInstructions;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.admin_billing_my_plan_how_to_pay_title.tr(), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
          const SizedBox(height: AppSpacing.xs),
          Text(LocaleKeys.admin_billing_my_plan_how_to_pay.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
          if (instructions != null) ...[
            const SizedBox(height: AppSpacing.md),
            SelectableText(instructions, style: AppTextStyles.body.copyWith(color: palette.ink)),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildCatalog(PlansCatalogModel catalog, MySubscriptionModel subscription, String locale) {
    final palette = context.palette;
    final rulesKey = catalog.trialMonths > 0 ? LocaleKeys.admin_billing_plans_rules : LocaleKeys.admin_billing_plans_rules_no_trial;
    final rules = rulesKey.tr(
      namedArgs: {'trial': describeDuration(catalog.trialMonths, DurationUnit.month), 'grace': describeDuration(catalog.graceDays, DurationUnit.day)},
    );
    return [
      const SizedBox(height: AppSpacing.xl),
      _sectionTitle(LocaleKeys.admin_billing_plans_title.tr()),
      Text(rules, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
      const SizedBox(height: AppSpacing.md),
      for (final offer in catalog.plans)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: PlanOfferCard(offer: offer, locale: locale, isCurrent: offer.plan == subscription.plan),
        ),
    ];
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(text, style: AppTextStyles.sectionTitle.copyWith(color: context.palette.ink)),
  );

  Widget _fact(String label, String value, AppPalette palette) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.hairline),
    child: Row(
      children: [
        Expanded(child: Text(label, style: AppTextStyles.secondary.copyWith(color: palette.ink2))),
        Text(value, style: AppTextStyles.secondary.copyWith(color: palette.ink, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
