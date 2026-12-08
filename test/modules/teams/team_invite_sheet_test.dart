import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/theme/app_theme.dart';
import 'package:sport_platform/modules/teams/presentation/widgets/team_invite_sheet.dart';

import '../../support/real_translations.dart';

/// Lo que la hoja le pide a quien la abre: la acción de enviar. Anota los correos y responde lo que se le diga.
class _Sender {
  final List<String> sent = [];
  String? problemKey;

  Future<String?> call(String email) async {
    sent.add(email);
    return problemKey;
  }
}

class _Opener extends StatefulWidget {
  final _Sender sender;
  final void Function(String? invitedEmail) onClosed;

  const _Opener({required this.sender, required this.onClosed});

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async {
            final invited = await TeamInviteSheet.show(context: context, teamName: 'Los Tigres', onSend: widget.sender.call);
            widget.onClosed(invited);
          },
          child: const Text('abrir'),
        ),
      ),
    );
  }
}

Future<void> _openSheet(
  WidgetTester tester,
  _Sender sender, {
  required void Function(String? invitedEmail) onClosed,
  Locale locale = const Locale('es'),
  ThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpWithRealTranslations(tester, locale: locale, theme: theme, home: (_) => _Opener(sender: sender, onClosed: onClosed));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

Finder get _emailField => find.byType(TextFormField);

void main() {
  setUpAll(initRealTranslations);

  testWidgets('pide solo el correo y dice a qué equipo se invita', (tester) async {
    await _openSheet(tester, _Sender(), onClosed: (_) {});

    expect(find.text('Invitar a Los Tigres'), findsOneWidget);
    expect(find.text('Correo del jugador'), findsOneWidget);
    expect(_emailField, findsOneWidget);
    expect(find.text('Enviar invitación'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('sin correo o con uno que no parece correo no envía nada y lo explica bajo el campo', (tester) async {
    final sender = _Sender();
    await _openSheet(tester, sender, onClosed: (_) {});

    await tester.tap(find.text('Enviar invitación'));
    await tester.pumpAndSettle();
    expect(find.text('Ingresa tu correo'), findsOneWidget);

    await tester.enterText(_emailField, 'luis.email.com');
    await tester.tap(find.text('Enviar invitación'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa un correo válido'), findsOneWidget);
    expect(sender.sent, isEmpty);
  });

  testWidgets('envía el correo sin espacios, se cierra con él y quien la abrió lo recibe', (tester) async {
    final sender = _Sender();
    String? closedWith = 'sin cerrar';
    await _openSheet(tester, sender, onClosed: (invited) => closedWith = invited);

    await tester.enterText(_emailField, '  luis@email.com ');
    await tester.tap(find.text('Enviar invitación'));
    await tester.pumpAndSettle();

    expect(sender.sent, ['luis@email.com']);
    expect(closedWith, 'luis@email.com');
    expect(find.text('Invitar a Los Tigres'), findsNothing);
  });

  testWidgets('si el backend lo rechaza, la hoja sigue abierta con el motivo y se puede corregir y reenviar', (tester) async {
    final sender = _Sender()..problemKey = 'mobile.teams.roster.errors.CANNOT_INVITE';
    String? closedWith = 'sin cerrar';
    await _openSheet(tester, sender, onClosed: (invited) => closedWith = invited);

    await tester.enterText(_emailField, 'luis@email.com');
    await tester.tap(find.text('Enviar invitación'));
    await tester.pumpAndSettle();

    expect(find.text('No se puede invitar a esa persona a este equipo.'), findsOneWidget);
    expect(closedWith, 'sin cerrar');

    // Al reintentar el aviso anterior se borra y, con otra respuesta, se cierra.
    sender.problemKey = null;
    await tester.enterText(_emailField, 'eva@email.com');
    await tester.tap(find.text('Enviar invitación'));
    await tester.pumpAndSettle();

    expect(sender.sent, ['luis@email.com', 'eva@email.com']);
    expect(closedWith, 'eva@email.com');
  });

  testWidgets('cancelar cierra la hoja sin enviar nada', (tester) async {
    final sender = _Sender();
    String? closedWith = 'sin cerrar';
    await _openSheet(tester, sender, onClosed: (invited) => closedWith = invited);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(sender.sent, isEmpty);
    expect(closedWith, isNull);
    expect(find.text('Invitar a Los Tigres'), findsNothing);
  });

  for (final (modeName, theme) in [('claro', AppTheme.light), ('oscuro', AppTheme.dark)]) {
    testWidgets('en modo $modeName se ve completa y el motivo del rechazo se lee', (tester) async {
      final sender = _Sender()..problemKey = 'mobile.teams.roster.errors.TEAM_INACTIVE';
      await _openSheet(tester, sender, theme: theme, onClosed: (_) {});

      await tester.enterText(_emailField, 'luis@email.com');
      await tester.tap(find.text('Enviar invitación'));
      await tester.pumpAndSettle();

      expect(find.text('Este equipo está inactivo y no puede recibir invitaciones.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, title, send) in [
    (const Locale('en'), 'Invite to Los Tigres', 'Send invitation'),
    (const Locale('fr'), 'Inviter dans Los Tigres', 'Envoyer l’invitation'),
    (const Locale('de'), 'Zu Los Tigres einladen', 'Einladung senden'),
  ]) {
    testWidgets('con la app en ${locale.languageCode} la hoja se muestra traducida', (tester) async {
      await _openSheet(tester, _Sender(), locale: locale, onClosed: (_) {});

      expect(find.text(title), findsOneWidget);
      expect(find.text(send), findsOneWidget);
    });
  }
}
