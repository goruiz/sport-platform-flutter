import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_expiry_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_filter.dart';
import 'package:sport_platform/modules/admin/billing/presentation/providers/billing_notifier.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/payments_list.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_edit_sheet.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_offer_card.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/subscription_manage_sheet.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/subscription_tile.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/filter_chips.dart';
import 'package:sport_platform/shared/widgets/option_picker_chip.dart';
import 'package:sport_platform/shared/widgets/underline_tabs.dart';

/// Las tres secciones de «Pagos y planes», en el orden de las pestañas.
enum _BillingTab { organizations, payments, plans }

/// «Pagos y planes» (`/billing`, solo el propietario): el plan de cada organización y hasta cuándo lo tiene (con «Gestionar»
/// para activar un plan, pasarla a Gratis o corregir días), el historial de pagos de todas y la edición de los planes. En el
/// teléfono las tres secciones son pestañas en vez de un bloque de planes sobre las pestañas, como en el panel web.
class BillingPage extends StatefulWidget {
  final MenuItemModel item;

  const BillingPage({super.key, required this.item});

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  static const String _allOrganizationsId = '';

  final _notifier = BillingNotifier();
  _BillingTab _tab = _BillingTab.organizations;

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

  String get _locale => context.locale.languageCode;

  Future<void> _manage(OrganizationSubscriptionModel subscription) async {
    final organizationId = await SubscriptionManageSheet.show(context, subscription: subscription, notifier: _notifier, locale: _locale);
    if (organizationId == null || !mounted) return;
    setState(() => _tab = _BillingTab.payments);
    await _notifier.filterPaymentsByOrganization(organizationId);
  }

  Future<void> _editPlan(PlanOfferModel offer) async {
    final saved = await PlanEditSheet.show(context, offer: offer, locale: _locale, onSave: (request) async => _notifier.savePlan(offer.plan, request));
    if (saved && mounted) AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      headerAction: IconButton(
        tooltip: LocaleKeys.admin_billing_overview_refresh.tr(),
        icon: const Icon(Icons.refresh),
        onPressed: _notifier.reload,
      ),
      body: ListenableBuilder(listenable: _notifier, builder: (_, _) => _buildBody()),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        UnderlineTabs(
          labels: [
            LocaleKeys.admin_billing_overview_organizations_title.tr(),
            LocaleKeys.admin_billing_overview_payments_title.tr(),
            LocaleKeys.admin_billing_overview_plans_title.tr(),
          ],
          selectedIndex: _tab.index,
          onChanged: (index) => setState(() => _tab = _BillingTab.values[index]),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: switch (_tab) {
            _BillingTab.organizations => _buildOrganizations(),
            _BillingTab.payments => _buildPayments(),
            _BillingTab.plans => _buildPlans(),
          },
        ),
      ],
    );
  }

  Widget _buildOrganizations() {
    final counts = _notifier.filterCounts;
    final rows = _notifier.pageRows;
    final hasAny = _notifier.subscriptionCount > 0;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
          child: AppSearchField(hint: LocaleKeys.admin_billing_overview_search_placeholder.tr(), onChanged: _notifier.search),
        ),
        FilterChips<SubscriptionFilter>(
          items: [
            for (final filter in SubscriptionFilter.values)
              FilterChipItem(value: filter, label: filter.translationKey.tr(), count: counts[filter]),
          ],
          selected: _notifier.filter,
          onSelected: _notifier.filterBy,
        ),
        if (_notifier.filter == SubscriptionFilter.expiringSoon)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 0),
            child: Text(
              LocaleKeys.admin_billing_overview_expiring_soon_hint.tr(namedArgs: {'days': '$expiringSoonDays'}),
              style: AppTextStyles.caption.copyWith(color: context.palette.ink3),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: rows.isEmpty,
            emptyState: AdminAsyncBody.empty(
              icon: hasAny ? Icons.search_off : Icons.business_outlined,
              title: LocaleKeys.admin_billing_overview_organizations_empty.tr(),
              subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
            ),
            child: RefreshIndicator(
              onRefresh: _notifier.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.listBottom),
                children: [
                  for (final row in rows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: SubscriptionTile(row: row, locale: _locale, onManage: () => _manage(row.subscription)),
                    ),
                  AdminPaginationBar(
                    firstNumber: _notifier.firstNumber,
                    lastNumber: _notifier.lastNumber,
                    total: _notifier.total,
                    hasPrevious: _notifier.hasPreviousOrganizations,
                    hasNext: _notifier.hasNextOrganizations,
                    onPrevious: _notifier.previousOrganizationsPage,
                    onNext: _notifier.nextOrganizationsPage,
                    isBusy: false,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPayments() {
    final options = [
      PickerOption(id: _allOrganizationsId, label: LocaleKeys.admin_billing_overview_all_payment_organizations.tr()),
      for (final organization in _notifier.paymentOrganizations) PickerOption(id: organization.id, label: organization.name),
    ];
    return RefreshIndicator(
      onRefresh: _notifier.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.listBottom),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: OptionPickerChip(
              options: options,
              selectedId: _notifier.paymentsOrganizationId ?? _allOrganizationsId,
              sheetTitle: LocaleKeys.admin_billing_overview_payment_organization_label.tr(),
              icon: Icons.business_outlined,
              onSelected: (id) => _notifier.filterPaymentsByOrganization(id == _allOrganizationsId ? null : id),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PaymentsList(
            page: _notifier.payments,
            isLoading: _notifier.isLoadingPayments,
            failed: _notifier.paymentsFailed,
            failureMessage: LocaleKeys.admin_common_load_error.tr(),
            emptyMessage: LocaleKeys.admin_billing_overview_payments_empty.tr(),
            locale: _locale,
            showOrganization: true,
            onRetry: () => _notifier.loadPayments(_notifier.paymentsPageIndex),
            onPrevious: () => _notifier.loadPayments(_notifier.paymentsPageIndex - 1),
            onNext: () => _notifier.loadPayments(_notifier.paymentsPageIndex + 1),
          ),
        ],
      ),
    );
  }

  Widget _buildPlans() {
    final catalog = _notifier.catalog;
    final palette = context.palette;
    return AdminAsyncBody(
      isLoading: _notifier.isLoading && catalog == null,
      errorMessage: catalog == null ? LocaleKeys.admin_billing_overview_errors_load_plans.tr() : null,
      onRetry: _notifier.load,
      isEmpty: false,
      emptyState: const SizedBox.shrink(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.listBottom),
        children: [
          Text(LocaleKeys.admin_billing_overview_plans_hint.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
          const SizedBox(height: AppSpacing.md),
          for (final offer in catalog?.plans ?? const <PlanOfferModel>[])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: PlanOfferCard(offer: offer, locale: _locale, onEdit: () => _editPlan(offer)),
            ),
        ],
      ),
    );
  }
}
