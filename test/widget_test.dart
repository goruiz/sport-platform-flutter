import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/di/service_locator.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/theme_preference.dart';
import 'package:de_rebote/core/theme/theme_preference_notifier.dart';
import 'package:de_rebote/main.dart';

/// Pinta la app y espera, fuera del reloj simulado, a que EasyLocalization termine de leer los diccionarios (E/S real).
Future<void> _pumpApp(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('es')],
        path: 'assets/translations',
        fallbackLocale: const Locale('es'),
        startLocale: const Locale('es'),
        child: const DeRebote(),
      ),
    );
    for (var attempt = 0; attempt < 50 && find.byType(Navigator).evaluate().isEmpty; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
    }
  });
  await tester.pumpAndSettle();
}

void main() {
  late ThemePreferenceNotifier themePreference;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // EasyLocalization lee SharedPreferences al inicializarse: los valores simulados van antes.
    SharedPreferences.setMockInitialValues({});
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
    // En los tests no existe el plugin de enlaces: sin esto su canal lanza MissingPluginException a destiempo.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.llfbandit.app_links/events'),
      (_) async => null,
    );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    themePreference = ThemePreferenceNotifier();
    getIt.registerSingleton<ThemePreferenceNotifier>(themePreference);
  });

  tearDown(() => getIt.unregister<ThemePreferenceNotifier>());

  testWidgets('shows the login page when there is no saved session',
      (WidgetTester tester) async {
    await _pumpApp(tester);

    expect(find.text(LocaleKeys.login_welcome_back.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.login_sign_in.tr()), findsOneWidget);
  });

  testWidgets('la app sigue la preferencia de tema y cambia al instante', (WidgetTester tester) async {
    await tester.runAsync(() => themePreference.select(ThemePreference.dark));
    await _pumpApp(tester);
    BuildContext appContext() => tester.element(find.byType(Navigator).first);

    expect(Theme.of(appContext()).brightness, Brightness.dark);
    expect(appContext().palette.bg, AppPalette.dark.bg);

    await tester.runAsync(() => themePreference.select(ThemePreference.light));
    await tester.pumpAndSettle();

    expect(Theme.of(appContext()).brightness, Brightness.light);
    expect(appContext().palette.bg, AppPalette.light.bg);
  });
}
