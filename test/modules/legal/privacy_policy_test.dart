import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/config/app_config.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/theme/app_theme.dart';
import 'package:de_rebote/modules/legal/presentation/pages/privacy_policy_page.dart';

import '../../support/real_translations.dart';

void main() {
  setUpAll(initRealTranslations);

  testWidgets('la política se lee en cada idioma, con el responsable y su correo puestos', (tester) async {
    for (final locale in supportedTestLocales) {
      tester.view.physicalSize = const Size(1200, 30000);
      addTearDown(tester.view.reset);
      await pumpWithRealTranslations(tester, locale: locale, theme: AppTheme.light, home: (_) => const PrivacyPolicyPage());

      expect(find.textContaining(AppConfig.legalContactEmail), findsWidgets, reason: locale.languageCode);
      expect(find.text(LocaleKeys.privacy_delete_account_link.tr()), findsOneWidget, reason: locale.languageCode);
      expect(find.textContaining('{'), findsNothing, reason: locale.languageCode);
      expect(find.textContaining('privacy.'), findsNothing, reason: locale.languageCode);

      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
