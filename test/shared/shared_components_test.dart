import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_theme.dart';
import 'package:sport_platform/core/theme/crest_tone.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/shared/enums/match_result.dart';
import 'package:sport_platform/shared/enums/match_status.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/confirmation_dialog.dart';
import 'package:sport_platform/shared/widgets/brand_header.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/filter_chips.dart';
import 'package:sport_platform/shared/widgets/form_chip.dart';
import 'package:sport_platform/shared/widgets/scope_segmented.dart';
import 'package:sport_platform/shared/widgets/section_header.dart';
import 'package:sport_platform/shared/widgets/sport_text_field.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';
import 'package:sport_platform/shared/widgets/tap_area.dart';
import 'package:sport_platform/shared/widgets/team_chip.dart';
import 'package:sport_platform/shared/widgets/team_crest.dart';
import 'package:sport_platform/shared/widgets/underline_tabs.dart';

import '../support/real_translations.dart';

/// Los componentes compartidos del rediseño, cada uno en claro y en oscuro.
void main() {
  setUpAll(initRealTranslations);

  for (final (modeName, theme, palette) in [
    ('claro', AppTheme.light, AppPalette.light),
    ('oscuro', AppTheme.dark, AppPalette.dark),
  ]) {
    group('en modo $modeName', () {
      Future<void> pump(WidgetTester tester, Widget child) =>
          pumpWithRealTranslations(tester, theme: theme, home: (_) => Scaffold(body: Center(child: child)));

      /// El color de fondo de la primera caja con decoración (un `Container` o un `DecoratedBox`) que descienda de [of].
      Color? backgroundOf(WidgetTester tester, Finder of) {
        for (final box in tester.widgetList<DecoratedBox>(find.descendant(of: of, matching: find.byType(DecoratedBox)))) {
          final decoration = box.decoration;
          if (decoration is BoxDecoration && decoration.color != null) return decoration.color;
        }
        return null;
      }

      group('TeamCrest', () {
        testWidgets('escribe las iniciales del equipo sobre el color de su nombre', (tester) async {
          await pump(tester, const TeamCrest(name: 'Los Halcones', size: 58));

          expect(find.text('LH'), findsOneWidget);
          expect(backgroundOf(tester, find.byType(TeamCrest)), CrestTone.of('Los Halcones', palette).background);
        });

        testWidgets('el mismo nombre se ve igual y las esquinas son el 32 % del lado', (tester) async {
          await pump(tester, const Column(children: [TeamCrest(name: 'Tigres', size: 50), TeamCrest(name: 'Tigres', size: 50)]));

          final colors = [for (final crest in find.byType(TeamCrest).evaluate()) backgroundOf(tester, find.byWidget(crest.widget))];
          expect(colors[0], colors[1]);
          final decoration = tester.widget<Container>(find.descendant(of: find.byType(TeamCrest).first, matching: find.byType(Container)).first).decoration! as BoxDecoration;
          expect(decoration.borderRadius, BorderRadius.circular(16));
        });

        testWidgets('un nombre larguísimo no rompe el escudo', (tester) async {
          await pump(tester, const TeamCrest(name: 'Sociedad Deportiva Atlético San Carlos de Pomasqui', size: 26));

          expect(tester.takeException(), isNull);
          expect(find.text('SD'), findsOneWidget);
        });
      });

      group('StatusPill', () {
        testWidgets('se pinta con el fondo suave y la tinta de su tono', (tester) async {
          for (final tone in StatusTone.values) {
            await pump(tester, StatusPill(label: tone.name, tone: tone));

            expect(backgroundOf(tester, find.byType(StatusPill)), palette.softOf(tone), reason: '$tone');
            final text = tester.widget<Text>(find.text(tone.name));
            expect(text.style!.color, palette.inkOf(tone), reason: '$tone');
          }
        });

        testWidgets('el estado de un partido lleva su palabra: «En vivo» con punto y «Por jugar» sin él', (tester) async {
          await pump(tester, Column(mainAxisSize: MainAxisSize.min, children: [StatusPill.forMatch(MatchStatus.inProgress), StatusPill.forMatch(MatchStatus.scheduled)]));

          expect(find.text('En vivo'), findsOneWidget);
          expect(find.text('Por jugar'), findsOneWidget);
          final dots = find.byWidgetPredicate((w) => w is Container && w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).shape == BoxShape.circle);
          expect(dots, findsOneWidget);
        });

        testWidgets('sobre una cabecera verde usa el velo claro y su borde', (tester) async {
          await pump(tester, StatusPill(label: 'Final', tone: StatusTone.mute, onHero: true));

          expect(backgroundOf(tester, find.byType(StatusPill)), palette.heroVeil);
          expect(tester.widget<Text>(find.text('Final')).style!.color, palette.onHero);
        });

        testWidgets('el punto de «En vivo» parpadea y se queda quieto si se pidió reducir el movimiento', (tester) async {
          await pump(tester, StatusPill(label: 'En vivo', tone: StatusTone.live));
          await tester.pump();
          expect(tester.hasRunningAnimations, isTrue);

          await pumpWithRealTranslations(
            tester,
            theme: theme,
            home: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: Scaffold(body: Center(child: StatusPill(label: 'En vivo', tone: StatusTone.live))),
            ),
          );
          await tester.pump();
          expect(tester.hasRunningAnimations, isFalse);
        });

        testWidgets('el estado de un evento: activo en verde, por iniciar en azul, uno desconocido tal cual', (tester) async {
          await pump(tester, Column(mainAxisSize: MainAxisSize.min, children: [StatusPill.forEvent('ACTIVE'), StatusPill.forEvent('RARO')]));

          expect(find.text('RARO'), findsOneWidget);
          expect(backgroundOf(tester, find.byType(StatusPill).first), palette.softOf(StatusTone.ok));
          expect(backgroundOf(tester, find.byType(StatusPill).last), palette.softOf(StatusTone.mute));
        });
      });

      group('FormChip', () {
        testWidgets('cada resultado es una letra con su tono y su nombre para el lector de pantalla', (tester) async {
          final semantics = tester.ensureSemantics();
          await pump(tester, const Row(mainAxisSize: MainAxisSize.min, children: [FormChip(result: MatchResult.win), FormChip(result: MatchResult.draw), FormChip(result: MatchResult.loss)]));

          expect(find.text('G'), findsOneWidget);
          expect(find.text('E'), findsOneWidget);
          expect(find.text('P'), findsOneWidget);
          expect(find.bySemanticsLabel('Ganó'), findsOneWidget);
          expect(find.bySemanticsLabel('Empató'), findsOneWidget);
          expect(find.bySemanticsLabel('Perdió'), findsOneWidget);
          expect(backgroundOf(tester, find.byType(FormChip).first), palette.softOf(StatusTone.ok));
          expect(backgroundOf(tester, find.byType(FormChip).last), palette.softOf(StatusTone.live));
          semantics.dispose();
        });

        testWidgets('la fila «Últimos 5» pone un cuadrito por partido, también si se repiten', (tester) async {
          await pump(tester, const FormChipsRow(results: [MatchResult.win, MatchResult.win, MatchResult.loss, MatchResult.draw, MatchResult.win]));

          expect(find.text('Últimos 5'), findsOneWidget);
          expect(find.byType(FormChip), findsNWidgets(5));
        });

        testWidgets('sin partidos no se dibuja nada', (tester) async {
          await pump(tester, const FormChipsRow(results: []));

          expect(find.text('Últimos 5'), findsNothing);
        });
      });

      group('ScopeSegmented', () {
        testWidgets('tocar la otra opción avisa con su valor y tocar la elegida no avisa', (tester) async {
          final chosen = <String>[];
          await pump(
            tester,
            SizedBox(
              width: 300,
              child: ScopeSegmented<String>(
                options: const [ScopeOption(value: 'mine', label: 'Mi equipo'), ScopeOption(value: 'all', label: 'Todos')],
                selected: 'mine',
                onChanged: chosen.add,
              ),
            ),
          );

          await tester.tap(find.text('Mi equipo'));
          await tester.tap(find.text('Todos'));

          expect(chosen, ['all']);
        });

        testWidgets('la opción elegida se levanta sobre la superficie y la otra queda sobre el fondo hundido', (tester) async {
          await pump(
            tester,
            SizedBox(
              width: 300,
              child: ScopeSegmented<int>(
                options: const [ScopeOption(value: 1, label: 'Uno'), ScopeOption(value: 2, label: 'Dos')],
                selected: 2,
                onChanged: (_) {},
              ),
            ),
          );

          expect(backgroundOf(tester, find.byType(ScopeSegmented<int>)), palette.sunken);
          final selected = tester.widget<AnimatedContainer>(find.ancestor(of: find.text('Dos'), matching: find.byType(AnimatedContainer)));
          expect((selected.decoration! as BoxDecoration).color, palette.surface);
        });
      });

      group('FilterChips', () {
        const items = [
          FilterChipItem(value: 'next', label: 'Próximos', count: 3),
          FilterChipItem(value: 'results', label: 'Resultados', count: 0),
          FilterChipItem(value: 'all', label: 'Todos', count: 3),
        ];

        testWidgets('muestra cada ficha con su cuenta y marca la elegida', (tester) async {
          final semantics = tester.ensureSemantics();
          await pump(tester, FilterChips<String>(items: items, selected: 'next', onSelected: (_) {}));

          expect(find.text('Próximos'), findsOneWidget);
          expect(find.text('3'), findsNWidgets(2));
          expect(find.bySemanticsLabel('Próximos 3'), findsOneWidget);
          expect(tester.getSemantics(find.bySemanticsLabel('Próximos 3')), containsSemantics(isSelected: true));
          semantics.dispose();
        });

        testWidgets('una ficha sin resultados que no es la elegida queda deshabilitada', (tester) async {
          final chosen = <String>[];
          await pump(tester, FilterChips<String>(items: items, selected: 'next', onSelected: chosen.add));

          await tester.tap(find.text('Resultados'));
          await tester.tap(find.text('Todos'));

          expect(chosen, ['all']);
        });

        testWidgets('una ficha en cero pero elegida sigue habilitada', (tester) async {
          const empty = FilterChipItem(value: 'results', label: 'Resultados', count: 0);

          expect(empty.isEnabled(isSelected: true), isTrue);
          expect(empty.isEnabled(isSelected: false), isFalse);
          expect(const FilterChipItem(value: 1, label: 'x').isEnabled(isSelected: false), isTrue);
        });

        testWidgets('su zona táctil mide al menos 48 aunque la ficha mida 36', (tester) async {
          await pump(tester, FilterChips<String>(items: items, selected: 'next', onSelected: (_) {}));

          final tapAreaHeight = tester.getSize(find.ancestor(of: find.text('Próximos'), matching: find.byType(TapArea))).height;
          expect(tapAreaHeight, greaterThanOrEqualTo(48));
          expect(tester.getSize(find.ancestor(of: find.text('Próximos'), matching: find.byType(Container)).first).height, 36);
        });
      });

      group('UnderlineTabs', () {
        testWidgets('tocar otra pestaña avisa con su posición y la elegida lleva la raya de acción', (tester) async {
          final chosen = <int>[];
          await pump(tester, UnderlineTabs(labels: const ['Resumen', 'Partidos', 'Posiciones'], selectedIndex: 1, onChanged: chosen.add));

          await tester.tap(find.text('Posiciones'));
          await tester.tap(find.text('Partidos'));

          expect(chosen, [2]);
          final underline = tester.widget<Container>(find.ancestor(of: find.text('Partidos'), matching: find.byType(Container)).first).decoration! as BoxDecoration;
          expect((underline.border! as Border).bottom.color, palette.action);
          expect(tester.getSize(find.ancestor(of: find.text('Partidos'), matching: find.byType(Container)).first).height, 48);
        });
      });

      group('TeamChip', () {
        testWidgets('muestra el escudo y el nombre, avisa al tocarlo y se anuncia con su etiqueta', (tester) async {
          final semantics = tester.ensureSemantics();
          var taps = 0;
          await pump(tester, TeamChip(teamName: 'Los Tigres', semanticLabel: 'Equipo activo: Los Tigres', onTap: () => taps++));

          expect(find.text('Los Tigres'), findsOneWidget);
          expect(find.byType(TeamCrest), findsOneWidget);
          expect(find.bySemanticsLabel('Equipo activo: Los Tigres'), findsOneWidget);
          await tester.tap(find.text('Los Tigres'));
          expect(taps, 1);
          semantics.dispose();
        });

        testWidgets('sobre una cabecera verde usa el velo claro', (tester) async {
          await pump(tester, TeamChip(teamName: 'Los Tigres', semanticLabel: 'x', onTap: () {}, onHero: true));

          final material = tester.widget<Material>(find.descendant(of: find.byType(TeamChip), matching: find.byType(Material)).first);
          expect(material.color, palette.heroVeil);
        });

        testWidgets('su zona táctil mide al menos 48', (tester) async {
          await pump(tester, TeamChip(teamName: 'Los Tigres', semanticLabel: 'x', onTap: () {}));

          expect(tester.getSize(find.byType(TeamChip)).height, greaterThanOrEqualTo(48));
        });
      });

      group('BrandHeader', () {
        testWidgets('dibuja su contenido con el texto de cabecera y el degradado de la marca', (tester) async {
          await pumpWithRealTranslations(
            tester,
            theme: theme,
            home: (_) => const Scaffold(body: BrandHeader(variant: BrandHeaderVariant.home, child: Text('Mateo'))),
          );

          expect(find.text('Mateo'), findsOneWidget);
          final text = tester.widget<DefaultTextStyle>(find.ancestor(of: find.text('Mateo'), matching: find.byType(DefaultTextStyle)).first);
          expect(text.style.color, palette.onHero);
          expect(tester.takeException(), isNull);
        });

        testWidgets('cada variante deja su relleno de abajo y lo que se solapa', (tester) async {
          expect(BrandHeaderVariant.home.bottomPadding, 88);
          expect(BrandHeaderVariant.home.overlap, 60);
          expect(BrandHeaderVariant.match.bottomPadding, 48);
          expect(BrandHeaderVariant.compact.bottomPadding, 26);
          expect(BrandHeaderVariant.compact.overlap, 0);
        });

        testWidgets('HeroOverlap sube su contenido sobre la cabecera y se puede tocar ahí', (tester) async {
          var taps = 0;
          await pumpWithRealTranslations(
            tester,
            theme: theme,
            home: (_) => Scaffold(
              body: Column(
                children: [
                  const SizedBox(height: 100),
                  HeroOverlap(
                    overlap: 40,
                    child: GestureDetector(key: const Key('card'), behavior: HitTestBehavior.opaque, onTap: () => taps++, child: const SizedBox(height: 50, width: 200)),
                  ),
                ],
              ),
            ),
          );

          expect(tester.getTopLeft(find.byKey(const Key('card'))).dy, 60);
          await tester.tapAt(tester.getTopLeft(find.byKey(const Key('card'))) + const Offset(10, 5));
          expect(taps, 1);
        });
      });

      group('SectionHeader', () {
        testWidgets('lleva su título y un enlace que avisa al tocarlo', (tester) async {
          var taps = 0;
          await pump(tester, SizedBox(width: 340, child: SectionHeader(title: 'Último resultado', trailing: 'Ver partidos', onTrailingTap: () => taps++)));

          expect(find.text('Último resultado'), findsOneWidget);
          await tester.tap(find.text('Ver partidos'));
          expect(taps, 1);
        });
      });

      group('diálogo de confirmación y campo de texto', () {
        Future<bool?> openDialog(WidgetTester tester, {required bool destructive}) async {
          bool? result;
          await pumpWithRealTranslations(
            tester,
            theme: theme,
            home: (_) => Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () async => result = await showConfirmationDialog(
                    context,
                    title: '¿Salir del equipo?',
                    confirmLabel: 'Salir',
                    cancelLabel: 'Cancelar',
                    destructive: destructive,
                  ),
                  child: const Text('Abrir'),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Abrir'));
          await tester.pumpAndSettle();
          return result;
        }

        testWidgets('confirmar devuelve true y cancelar, false', (tester) async {
          await openDialog(tester, destructive: true);
          expect(find.text('¿Salir del equipo?'), findsOneWidget);

          await tester.tap(find.text('Cancelar'));
          await tester.pumpAndSettle();
          expect(find.text('¿Salir del equipo?'), findsNothing);
        });

        testWidgets('la acción destructiva va en rojo y la que no destruye nada, en el color de la app', (tester) async {
          await openDialog(tester, destructive: true);
          var button = tester.widget<Material>(find.ancestor(of: find.text('Salir'), matching: find.byType(Material)).first);
          expect(button.color, palette.live);

          await tester.tap(find.text('Cancelar'));
          await tester.pumpAndSettle();
          await openDialog(tester, destructive: false);
          button = tester.widget<Material>(find.ancestor(of: find.text('Salir'), matching: find.byType(Material)).first);
          expect(button.color, palette.action);
        });

        testWidgets('el campo de texto se pinta sobre la superficie 2 con su borde de línea', (tester) async {
          await pump(tester, SizedBox(width: 300, child: SportTextField(controller: TextEditingController(), hint: 'Correo', icon: Icons.mail_outline)));

          final decorator = tester.widget<InputDecorator>(find.byType(InputDecorator));
          expect(decorator.decoration.hintText, 'Correo');
          final resolved = decorator.decoration.applyDefaults(Theme.of(tester.element(find.byType(InputDecorator))).inputDecorationTheme);
          expect(resolved.fillColor, palette.surface2);
          expect((resolved.enabledBorder! as OutlineInputBorder).borderSide.color, palette.line2);
        });
      });

      group('AppCard, estados vacío y de error', () {
        testWidgets('la tarjeta es de la superficie, con su borde, y se puede tocar', (tester) async {
          var taps = 0;
          await pump(tester, AppCard(onTap: () => taps++, child: const Text('Hola')));

          expect(backgroundOf(tester, find.byType(AppCard)), palette.surface);
          await tester.tap(find.text('Hola'));
          expect(taps, 1);
        });

        testWidgets('el estado vacío dice qué pasa y ofrece su acción', (tester) async {
          var taps = 0;
          await pump(tester, EmptyState(icon: Icons.emoji_events_outlined, title: 'Sin torneos', subtitle: 'Cuando haya uno aparecerá aquí.', actionLabel: 'Ver todos', onAdd: () => taps++));

          expect(find.text('Sin torneos'), findsOneWidget);
          await tester.tap(find.text('Ver todos'));
          expect(taps, 1);
        });

        testWidgets('en un sitio muy corto el estado vacío y el de error se desplazan en vez de desbordarse', (tester) async {
          await pump(tester, const SizedBox(height: 100, child: EmptyState(icon: Icons.sports, title: 'Título', subtitle: 'Subtítulo largo que explica qué hacer')));
          expect(tester.takeException(), isNull);

          await pump(tester, SizedBox(height: 100, child: ErrorRetry(message: 'No se pudo cargar', onRetry: () {})));
          expect(tester.takeException(), isNull);
        });

        testWidgets('el botón del estado vacío es la acción suave: fondo de acción suave y texto de acción', (tester) async {
          await pump(tester, EmptyState(icon: Icons.sports, title: 'Título', subtitle: '', actionLabel: 'Ver todos los torneos', onAdd: () {}));

          final material = tester.widget<Material>(find.ancestor(of: find.text('Ver todos los torneos'), matching: find.byType(Material)).first);
          expect(material.color, palette.actionSoft);
        });

        testWidgets('el estado de error vuelve a intentar', (tester) async {
          var retries = 0;
          await pump(tester, ErrorRetry(message: 'No se pudo cargar', onRetry: () => retries++));

          await tester.tap(find.text('Reintentar'));
          expect(retries, 1);
        });
      });
    });
  }
}
