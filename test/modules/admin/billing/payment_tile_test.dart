import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_theme.dart';
import 'package:de_rebote/modules/admin/billing/data/models/payment_model.dart';
import 'package:de_rebote/modules/admin/billing/presentation/widgets/payment_tile.dart';

import '../../../support/real_translations.dart';

void main() {
  setUpAll(initRealTranslations);

  final payment = PaymentModel.fromJson({
    'id': '1',
    'plan': 'PRO',
    'status': 'PAID',
    'provider': 'MANUAL_CASH',
    'amountCents': 1500,
    'currency': 'USD',
    'periodDays': 30,
    'createdAt': '2026-12-20T10:00:00',
    'note': 'Recibo 12',
  });

  Future<void> pumpTile(WidgetTester tester, {required bool showsHowItWasPaid}) => pumpWithRealTranslations(
    tester,
    theme: AppTheme.light,
    home: (_) => Scaffold(body: PaymentTile(payment: payment, locale: 'es', showsHowItWasPaid: showsHowItWasPaid)),
  );

  testWidgets('a quien contrata no se le dice cómo se pagó: Google Play no deja hablar de pagos por fuera', (tester) async {
    await pumpTile(tester, showsHowItWasPaid: false);

    expect(find.textContaining('Efectivo'), findsNothing);
    expect(find.text('Recibo 12'), findsNothing);
  });

  testWidgets('el propietario sí ve cómo se pagó y la nota', (tester) async {
    await pumpTile(tester, showsHowItWasPaid: true);

    expect(find.textContaining('Efectivo'), findsOneWidget);
    expect(find.text('Recibo 12'), findsOneWidget);
  });
}
