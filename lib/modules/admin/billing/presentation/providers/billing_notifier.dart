import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/billing/data/datasource/billing_service.dart';
import 'package:sport_platform/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/payment_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/billing_requests.dart';
import 'package:sport_platform/modules/admin/billing/domain/local_date_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_tier.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_filter.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_list_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/shared/domain/pagination.dart';

/// Una organización a la que se pueden acotar los pagos.
class PaymentOrganizationOption {
  final String id;
  final String name;

  const PaymentOrganizationOption({required this.id, required this.name});
}

/// El estado de «Pagos y planes» (la pantalla del propietario): qué plan tiene cada organización y hasta cuándo, los pagos de
/// todas y los planes que él edita. Las organizaciones son tantas como clientes y el backend no las pagina, así que su búsqueda
/// y sus filtros corren aquí; los pagos sí los pagina el servidor. Se crea en el `State` de la página.
class BillingNotifier extends ChangeNotifier {
  static const int organizationsPageSize = 10;
  static const int paymentsPageSize = 10;

  /// Cuántos pagos recientes de una organización muestra la hoja de gestión.
  static const int historySize = 5;

  final BillingService _service;

  BillingNotifier({BillingService? service}) : _service = service ?? BillingService();

  List<OrganizationSubscriptionModel> _subscriptions = const [];
  PlansCatalogModel? _catalog;
  bool _catalogFailed = false;

  /// `yyyy-MM-dd`, leído al cargar: todos los «vence en…» de la pantalla cuentan desde el mismo día.
  String _today = todayAsLocalDate();
  String _query = '';
  SubscriptionFilter _filter = SubscriptionFilter.all;
  int _organizationsPageIndex = 0;
  bool _isLoading = true;
  String? _errorKey;

  PageResult<PaymentModel>? _payments;
  int _paymentsPageIndex = 0;
  String? _paymentsOrganizationId;
  int _paymentsRequest = 0;
  bool _isLoadingPayments = true;
  bool _paymentsFailed = false;
  bool _disposed = false;

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura de las organizaciones; null si no falló.
  String? get errorKey => _errorKey;
  PlansCatalogModel? get catalog => _catalog;
  bool get catalogFailed => _catalogFailed;
  String get today => _today;
  String get query => _query;
  SubscriptionFilter get filter => _filter;
  int get subscriptionCount => _subscriptions.length;

  List<SubscriptionRow> get _allRows => [for (final subscription in _subscriptions) buildSubscriptionRow(subscription, _today)];

  List<SubscriptionRow> get _matchingRows => sortSubscriptionRows(filterSubscriptionRows(_allRows, query: _query, filter: _filter), _filter);

  /// Cuántas organizaciones da cada filtro: el número de cada ficha cuenta todas, sin la búsqueda.
  Map<SubscriptionFilter, int> get filterCounts => countByFilter(_allRows);

  int get total => _matchingRows.length;
  int get organizationsPageIndex => clampPageIndex(_organizationsPageIndex, total, organizationsPageSize);
  List<SubscriptionRow> get pageRows =>
      paginateItems(_matchingRows, pageIndex: organizationsPageIndex, pageSize: organizationsPageSize);
  int get firstNumber => total == 0 ? 0 : organizationsPageIndex * organizationsPageSize + 1;
  int get lastNumber => total == 0 ? 0 : organizationsPageIndex * organizationsPageSize + pageRows.length;
  bool get hasPreviousOrganizations => organizationsPageIndex > 0;
  bool get hasNextOrganizations => organizationsPageIndex < lastPageIndexOf(total, organizationsPageSize);

  PageResult<PaymentModel>? get payments => _payments;
  int get paymentsPageIndex => _paymentsPageIndex;
  String? get paymentsOrganizationId => _paymentsOrganizationId;
  bool get isLoadingPayments => _isLoadingPayments;
  bool get paymentsFailed => _paymentsFailed;

  /// Las organizaciones a las que se pueden acotar los pagos, por nombre.
  List<PaymentOrganizationOption> get paymentOrganizations =>
      [
        for (final subscription in _subscriptions)
          PaymentOrganizationOption(id: subscription.organizationId, name: subscription.organizationName),
      ]..sort((a, b) => foldForComparison(a.name).compareTo(foldForComparison(b.name)));

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    _today = todayAsLocalDate();
    _notify();
    final catalog = _loadCatalog();
    final payments = loadPayments(_paymentsPageIndex);
    try {
      _subscriptions = await _service.getOrganizationSubscriptions();
    } catch (error, stackTrace) {
      AppLogger.error('BillingNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_billing_overview_errors_load;
    }
    await catalog;
    await payments;
    _isLoading = false;
    _notify();
  }

  /// Recarga lo que cambia con el tiempo (organizaciones, planes y pagos) sin dejar la pantalla en blanco.
  Future<void> reload() => load();

  Future<void> _loadCatalog() async {
    try {
      _catalog = await _service.getPlansCatalog();
      _catalogFailed = false;
    } catch (error, stackTrace) {
      AppLogger.error('BillingNotifier._loadCatalog', error, stackTrace);
      _catalogFailed = true;
    }
  }

  void search(String query) {
    _query = query;
    _organizationsPageIndex = 0;
    _notify();
  }

  void filterBy(SubscriptionFilter filter) {
    _filter = filter;
    _organizationsPageIndex = 0;
    _notify();
  }

  void previousOrganizationsPage() => _goToOrganizationsPage(organizationsPageIndex - 1);

  void nextOrganizationsPage() => _goToOrganizationsPage(organizationsPageIndex + 1);

  void _goToOrganizationsPage(int pageIndex) {
    _organizationsPageIndex = clampPageIndex(pageIndex, total, organizationsPageSize);
    _notify();
  }

  /// Lee la página [pageIndex] de los pagos. Una respuesta lenta de una página que ya se dejó nunca pisa a una más nueva.
  Future<void> loadPayments(int pageIndex) async {
    final request = ++_paymentsRequest;
    _paymentsPageIndex = pageIndex;
    _isLoadingPayments = true;
    _paymentsFailed = false;
    _notify();
    try {
      final page = await _service.getPayments(page: pageIndex, size: paymentsPageSize, organizationId: _paymentsOrganizationId);
      if (request != _paymentsRequest) return;
      if (page.content.isEmpty && page.page > 0) {
        await loadPayments(page.totalPages > 0 ? page.totalPages - 1 : 0);
        return;
      }
      _payments = page;
    } catch (error, stackTrace) {
      if (request != _paymentsRequest) return;
      AppLogger.error('BillingNotifier.loadPayments', error, stackTrace);
      _payments = null;
      _paymentsFailed = true;
    }
    _isLoadingPayments = false;
    _notify();
  }

  /// Acota los pagos a una organización (null = todas) y vuelve a la primera página.
  Future<void> filterPaymentsByOrganization(String? organizationId) {
    _paymentsOrganizationId = organizationId;
    return loadPayments(0);
  }

  /// Aplica a una organización el cambio que el propietario confirmó. El backend responde con la organización como quedó: su
  /// fila se reemplaza y, como activar un plan registra un pago, los pagos se leen de nuevo. Lanza el error de la petición
  /// para que la hoja lo explique.
  Future<OrganizationSubscriptionModel> applyChange(String organizationId, PendingBillingChange change) async {
    final updated = await switch (change) {
      ActivatePlanChange(:final request) => _service.registerManualPayment(organizationId, request),
      SwitchToFreeChange(:final note) => _service.setFreeByHand(organizationId, note),
      AdjustCoverageChange(:final request) => _service.adjustCoverage(organizationId, request),
    };
    _subscriptions = [for (final item in _subscriptions) item.organizationId == organizationId ? updated : item];
    _notify();
    unawaited(loadPayments(_paymentsPageIndex));
    return updated;
  }

  /// Guarda lo que el propietario cambió en un plan: rige para todas las organizaciones desde ya. Lanza el error de la petición.
  Future<PlanOfferModel> savePlan(PlanTier plan, PlanUpdateRequest request) async {
    final updated = await _service.updatePlan(plan, request);
    _catalog = _catalog?.replacing(updated);
    _notify();
    return updated;
  }

  /// Los últimos pagos de una organización, para la hoja de gestión.
  Future<PageResult<PaymentModel>> readHistory(String organizationId) =>
      _service.getPayments(page: 0, size: historySize, organizationId: organizationId);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
