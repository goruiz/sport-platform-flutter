import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/services/session_service.dart';
import 'package:sport_platform/modules/home/data/datasource/menu_service.dart';
import 'package:sport_platform/modules/home/presentation/pages/home_page.dart';
import 'package:sport_platform/modules/home/presentation/widgets/home_no_access_state.dart';
import 'package:sport_platform/modules/players/data/datasource/team_invitations_service.dart';
import 'package:sport_platform/modules/players/presentation/providers/invitations_notifier.dart';
import 'package:sport_platform/modules/users/data/datasource/account_service.dart';
import 'package:sport_platform/modules/users/presentation/providers/email_verification_notifier.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';

import '../../support/real_translations.dart';

/// El menú sale del backend según el rol de la cuenta. Una cuenta sin rol lo recibe vacío: sin pestañas ni Perfil donde
/// cerrar sesión, así que la pantalla tiene que decir por qué y ofrecer salir en vez de quedarse en blanco.
class _FakeMenuService extends MenuService {
  final Future<MenuResult> Function() onGetMenu;

  _FakeMenuService(this.onGetMenu);

  @override
  Future<MenuResult> getMenu() => onGetMenu();
}

void main() {
  setUpAll(initRealTranslations);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Lo que el inicio lee al abrirse (la campana y el aviso del correo); sin red, ambos fallan sin romper nada.
    getIt.registerSingleton<EmailVerificationNotifier>(EmailVerificationNotifier(AccountService()));
    getIt.registerSingleton<InvitationsNotifier>(
      InvitationsNotifier(TeamInvitationsService(), SessionService(resetSessionScopedState: () {})),
    );
  });
  tearDown(getIt.reset);

  Future<void> pumpHome(WidgetTester tester, Future<MenuResult> Function() onGetMenu) async {
    await pumpWithRealTranslations(tester, home: (_) => HomePage(menuService: _FakeMenuService(onGetMenu)));
    await tester.pump();
  }

  testWidgets('con el menú vacío dice que la cuenta no tiene opciones y no deja la pantalla en blanco', (tester) async {
    await pumpHome(tester, () async => const MenuResult(navItems: [], menuItems: []));

    expect(find.byType(HomeNoAccessState), findsOneWidget);
    expect(find.text('Tu cuenta aún no tiene opciones habilitadas'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
  });

  testWidgets('el botón de cerrar sesión pide confirmación antes de salir', (tester) async {
    await pumpHome(tester, () async => const MenuResult(navItems: [], menuItems: []));

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('¿Estás seguro de que deseas cerrar sesión?'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('mientras el menú carga no se dice que la cuenta no tiene opciones', (tester) async {
    final menuResponse = Completer<MenuResult>();
    await pumpHome(tester, () => menuResponse.future);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(HomeNoAccessState), findsNothing);

    // Se termina la lectura para no dejar un Future colgado.
    menuResponse.complete(const MenuResult(navItems: [], menuItems: []));
    await tester.pump();
  });

  testWidgets('si el menú falla se ofrece reintentar, no se dice que la cuenta no tiene opciones', (tester) async {
    await pumpHome(tester, () async => throw StateError('sin conexión'));

    expect(find.byType(ErrorRetry), findsOneWidget);
    expect(find.byType(HomeNoAccessState), findsNothing);
  });
}
