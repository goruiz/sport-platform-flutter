import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_theme.dart';
import 'package:sport_platform/core/theme/theme_preference_notifier.dart';
import 'package:sport_platform/modules/admin/home/data/admin_dashboard_service.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_dashboard_data.dart';
import 'package:sport_platform/modules/admin/home/presentation/pages/admin_home_tab.dart';
import 'package:sport_platform/shared/widgets/app_bottom_bar.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';

import '../../../support/real_translations.dart';

/// El administrador abre la app en el dashboard y llega al resto de las pantallas por el menú lateral, agrupado como el del
/// panel web. Lo que es de su cuenta (idioma, contraseña, salir) está siempre al pie del menú.
class _FakeDashboardService implements AdminDashboardService {
  @override
  Future<AdminDashboardData> load() async => const AdminDashboardData(events: [], teams: [], matches: []);
}

const _dashboard = MenuItemModel(id: 'd', name: 'Dashboard', url: '/dashboard', icon: 'cilSpeedometer');
const _events = MenuItemModel(id: 'e', name: 'Eventos', url: '/events', icon: 'cilCalendar');
const _teams = MenuItemModel(id: 't', name: 'Equipos', url: '/teams', icon: 'cilShieldAlt');
const _users = MenuItemModel(id: 'u', name: 'Usuarios', url: '/users', icon: 'cilPeople');
const _competition = MenuItemModel(id: 'c', name: 'Competición', icon: 'cilSoccer', children: [_events, _teams]);

void main() {
  setUpAll(initRealTranslations);

  // El botón de tema de la barra lee su estado del localizador de servicios.
  setUp(() => getIt.registerSingleton<ThemePreferenceNotifier>(ThemePreferenceNotifier()));
  tearDown(getIt.reset);

  Future<void> pumpHome(
    WidgetTester tester, {
    List<MenuItemModel> menuItems = const [_dashboard, _competition, _users],
    bool isLoadingMenu = false,
    bool menuError = false,
    VoidCallback? onRetryMenu,
  }) async {
    await pumpWithRealTranslations(
      tester,
      theme: AppTheme.light,
      home: (_) => AdminHomeTab(
        menuItems: menuItems,
        isLoadingMenu: isLoadingMenu,
        menuError: menuError,
        onRetryMenu: onRetryMenu ?? () {},
        dashboardService: _FakeDashboardService(),
      ),
    );
    await tester.pump();
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
  }

  testWidgets('al abrir se ve el dashboard, no una lista de opciones', (tester) async {
    await pumpHome(tester);
    await tester.pumpAndSettle();

    expect(find.text('Panel de administración'), findsOneWidget);
    expect(find.text('Resumen'), findsOneWidget);
    expect(find.text('Competición'), findsNothing);
  });

  testWidgets('la barra inferior lleva Inicio, los accesos rápidos del rol y el botón del menú', (tester) async {
    await pumpHome(tester);
    await tester.pumpAndSettle();

    final bar = find.byType(AppBottomBar);
    expect(find.descendant(of: bar, matching: find.text('Inicio')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Eventos')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Usuarios')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Menú')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Equipos')), findsNothing);
  });

  testWidgets('el botón Menú de la barra inferior abre el menú lateral', (tester) async {
    await pumpHome(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: find.byType(AppBottomBar), matching: find.text('Menú')));
    await tester.pumpAndSettle();

    expect(find.text('Cerrar sesión'), findsOneWidget);
  });

  testWidgets('el menú lateral agrupa las pantallas y las enseña al desplegar un grupo', (tester) async {
    await pumpHome(tester);
    await tester.pumpAndSettle();
    await openMenu(tester);

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Competición'), findsOneWidget);
    expect(find.text('Equipos'), findsNothing);

    await tester.tap(find.text('Competición'));
    await tester.pumpAndSettle();

    expect(find.text('Equipos'), findsOneWidget);
    // Eventos está también en la barra inferior: una vez ahí y otra en el menú.
    expect(find.text('Eventos'), findsNWidgets(2));
  });

  testWidgets('el menú deja siempre a la vista idioma, contraseña y cerrar sesión', (tester) async {
    await pumpHome(tester);
    await tester.pumpAndSettle();
    await openMenu(tester);

    expect(find.text('Idioma'), findsOneWidget);
    expect(find.text('Cambiar contraseña'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
  });

  testWidgets('tocar Dashboard en el menú solo lo cierra: ya se está en él', (tester) async {
    await pumpHome(tester);
    await tester.pumpAndSettle();
    await openMenu(tester);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Cerrar sesión'), findsNothing);
    expect(find.text('Resumen'), findsOneWidget);
  });

  testWidgets('el dashboard se ve aunque el menú siga cargando', (tester) async {
    await pumpHome(tester, menuItems: const [], isLoadingMenu: true);
    await tester.pumpAndSettle();

    expect(find.text('Resumen'), findsOneWidget);
  });

  testWidgets('si el menú falla, el menú lateral ofrece reintentar y el dashboard sigue a la vista', (tester) async {
    var retries = 0;
    await pumpHome(tester, menuItems: const [], menuError: true, onRetryMenu: () => retries++);
    await tester.pumpAndSettle();
    expect(find.text('Resumen'), findsOneWidget);

    await openMenu(tester);
    expect(find.byType(ErrorRetry), findsOneWidget);

    await tester.tap(find.byType(OutlinedButton));
    expect(retries, 1);
  });
}
