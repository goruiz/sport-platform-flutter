import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:de_rebote/shared/widgets/account_age_fields.dart';

import '../../support/real_translations.dart';

void main() {
  setUpAll(initRealTranslations);

  final today = DateTime(2026, 11, 10);
  final formKey = GlobalKey<FormState>();

  Future<void> pumpFields(WidgetTester tester, {required DateTime birthDate, bool hasConsent = false}) =>
      pumpWithRealTranslations(
        tester,
        home: (_) => Scaffold(
          body: Form(
            key: formKey,
            child: AccountAgeFields(
              birthDate: birthDate,
              onBirthDateChanged: (_) {},
              hasGuardianConsent: hasConsent,
              onGuardianConsentChanged: (_) {},
              today: today,
            ),
          ),
        ),
      );

  testWidgets('con 14 años pide la autorización y sin marcarla el formulario no pasa', (tester) async {
    await pumpFields(tester, birthDate: DateTime(2012, 1, 1));

    expect(find.byType(CheckboxListTile), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
  });

  testWidgets('con la autorización marcada el formulario pasa', (tester) async {
    await pumpFields(tester, birthDate: DateTime(2012, 1, 1), hasConsent: true);

    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('desde los 15 años no pide nada', (tester) async {
    await pumpFields(tester, birthDate: DateTime(2000, 1, 1));

    expect(find.byType(CheckboxListTile), findsNothing);
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('con menos de 13 años se dice al momento y no hay casilla que lo salve', (tester) async {
    await pumpFields(tester, birthDate: DateTime(2016, 1, 1));
    await tester.pumpAndSettle();

    expect(find.textContaining('13'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(formKey.currentState!.validate(), isFalse);
  });
}
