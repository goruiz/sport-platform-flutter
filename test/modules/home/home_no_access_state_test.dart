import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/theme/app_theme.dart';
import 'package:sport_platform/modules/home/presentation/widgets/home_no_access_state.dart';

import '../../support/real_translations.dart';

/// Una cuenta sin ninguna opción de menú no se queda ante un fondo en blanco: se le dice por qué y puede cerrar sesión.
void main() {
  setUpAll(initRealTranslations);

  for (final (modeName, theme) in [('claro', AppTheme.light), ('oscuro', AppTheme.dark)]) {
    testWidgets('en modo $modeName dice que la cuenta no tiene opciones y ofrece cerrar sesión', (tester) async {
      var logOutRequests = 0;
      await pumpWithRealTranslations(
        tester,
        theme: theme,
        home: (_) => Scaffold(body: HomeNoAccessState(onLogOut: () => logOutRequests++)),
      );

      expect(find.text('Tu cuenta aún no tiene opciones habilitadas'), findsOneWidget);
      expect(find.textContaining('Pídele al organizador'), findsOneWidget);
      expect(find.text('Cerrar sesión'), findsOneWidget);
      expect(find.byIcon(Icons.logout), findsOneWidget);

      await tester.tap(find.text('Cerrar sesión'));

      expect(logOutRequests, 1);
    });
  }

  for (final (languageCode, title) in [
    ('es', 'Tu cuenta aún no tiene opciones habilitadas'),
    ('en', 'Your account has no options enabled yet'),
    ('fr', 'Votre compte n’a pas encore d’options activées'),
    ('de', 'Für dein Konto sind noch keine Optionen freigeschaltet'),
  ]) {
    testWidgets('el mensaje y el botón salen en $languageCode, sin dejar ninguna clave a la vista', (tester) async {
      await pumpWithRealTranslations(
        tester,
        locale: Locale(languageCode),
        home: (_) => Scaffold(body: HomeNoAccessState(onLogOut: () {})),
      );

      expect(find.text(title), findsOneWidget);
      expect(find.textContaining('home.no_access'), findsNothing);
      expect(find.textContaining('logout.'), findsNothing);
    });
  }
}
