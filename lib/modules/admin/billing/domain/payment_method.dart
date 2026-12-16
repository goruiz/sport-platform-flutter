import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Cómo se hizo un pago ya registrado (`PaymentProviderType` del backend). Los dos últimos solo existen en pagos guardados
/// cuando el cobro en línea aún no se había quitado.
enum PaymentProvider {
  manualTransfer('MANUAL_TRANSFER', LocaleKeys.admin_billing_payment_method_manual_transfer),
  manualCash('MANUAL_CASH', LocaleKeys.admin_billing_payment_method_manual_cash),
  manualCourtesy('MANUAL_COURTESY', LocaleKeys.admin_billing_payment_method_manual_courtesy),
  simulated('SIMULATED', LocaleKeys.admin_billing_payment_method_simulated),
  payphone('PAYPHONE', LocaleKeys.admin_billing_payment_method_payphone);

  const PaymentProvider(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;

  /// Null para un medio que esta versión no conoce: entonces se muestra tal como lo mandó el backend.
  static PaymentProvider? fromApi(String? code) {
    for (final provider in values) {
      if (provider.apiCode == code) return provider;
    }
    return null;
  }
}

/// Lo que el propietario elige al activar un plan a mano (`ManualPaymentMethod` del backend).
enum ManualPaymentMethod {
  transfer('TRANSFER', LocaleKeys.admin_billing_payment_method_manual_transfer),
  cash('CASH', LocaleKeys.admin_billing_payment_method_manual_cash),

  /// Un plan dado sin cobro: no mueve dinero, pero queda en el historial con su motivo.
  courtesy('COURTESY', LocaleKeys.admin_billing_payment_method_manual_courtesy);

  const ManualPaymentMethod(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;

  bool get movesMoney => this != courtesy;
}
