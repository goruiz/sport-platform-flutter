import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/billing/data/datasource/billing_service.dart';
import 'package:sport_platform/modules/admin/billing/data/models/my_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/payment_model.dart';
import 'package:sport_platform/modules/admin/billing/data/models/plan_offer_model.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';

/// El estado de «Mi plan» (la pantalla del organizador): su plan, lo que incluye cada plan y sus pagos. Se crea en el `State`
/// de la página.
class MyPlanNotifier extends ChangeNotifier {
  /// Los pagos son un historial corto: una página chica.
  static const int paymentsPageSize = 5;

  final BillingService _service;

  MyPlanNotifier({BillingService? service}) : _service = service ?? BillingService();

  MySubscriptionModel? _subscription;
  PlansCatalogModel? _catalog;
  PageResult<PaymentModel>? _payments;
  int _paymentsPageIndex = 0;
  int _paymentsRequest = 0;
  bool _isLoading = true;
  bool _isLoadingPayments = true;
  bool _paymentsFailed = false;
  String? _errorKey;
  bool _disposed = false;

  MySubscriptionModel? get subscription => _subscription;

  /// Solo explica los planes: si no se pudo leer, esa sección se omite y el resto sigue.
  PlansCatalogModel? get catalog => _catalog;
  PageResult<PaymentModel>? get payments => _payments;
  int get paymentsPageIndex => _paymentsPageIndex;
  bool get isLoading => _isLoading;
  bool get isLoadingPayments => _isLoadingPayments;
  bool get paymentsFailed => _paymentsFailed;

  /// La clave del texto de por qué falló la lectura del plan; null si no falló.
  String? get errorKey => _errorKey;

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    _notify();
    final catalog = _readCatalog();
    final payments = loadPayments(0);
    try {
      _subscription = await _service.getMySubscription();
    } catch (error, stackTrace) {
      AppLogger.error('MyPlanNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_billing_my_plan_errors_load;
    }
    _catalog = await catalog;
    await payments;
    _isLoading = false;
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
      final page = await _service.getMyPayments(page: pageIndex, size: paymentsPageSize);
      if (request != _paymentsRequest) return;
      if (page.content.isEmpty && page.page > 0) {
        await loadPayments(page.totalPages > 0 ? page.totalPages - 1 : 0);
        return;
      }
      _payments = page;
    } catch (error, stackTrace) {
      if (request != _paymentsRequest) return;
      AppLogger.error('MyPlanNotifier.loadPayments', error, stackTrace);
      _payments = null;
      _paymentsFailed = true;
    }
    _isLoadingPayments = false;
    _notify();
  }

  Future<PlansCatalogModel?> _readCatalog() async {
    try {
      return await _service.getPlansCatalog();
    } catch (error) {
      AppLogger.warning('MyPlanNotifier._readCatalog', error);
      return null;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
