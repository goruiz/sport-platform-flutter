import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/theme/app_colors.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// El color opaco que se ve cuando [color] (con su transparencia) se pinta sobre [background].
Color _over(Color color, Color background) => Color.alphaBlend(color, background);

double _luminance(Color color) {
  double channel(double value) => value <= 0.03928 ? value / 12.92 : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b);
}

/// La razón de contraste de WCAG entre dos colores opacos (de 1 a 21).
double _contrast(Color a, Color b) {
  final lighter = math.max(_luminance(a), _luminance(b));
  final darker = math.min(_luminance(a), _luminance(b));
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  const minimumTextContrast = 4.5; // AA para texto normal

  for (final (name, palette) in [('claro', AppPalette.light), ('oscuro', AppPalette.dark)]) {
    group('paleta en modo $name', () {
      test('el texto cumple AA sobre las superficies', () {
        for (final text in [palette.ink, palette.ink2, palette.ink3]) {
          for (final surface in [palette.bg, palette.surface]) {
            expect(_contrast(text, surface), greaterThanOrEqualTo(minimumTextContrast), reason: '$text sobre $surface');
          }
        }
        expect(_contrast(palette.ink3, palette.sunken), greaterThanOrEqualTo(minimumTextContrast));
      });

      test('la tinta de cada estado cumple AA sobre su fondo suave y sobre la superficie', () {
        for (final tone in StatusTone.values) {
          final soft = _over(palette.softOf(tone), palette.surface);
          expect(_contrast(palette.inkOf(tone), soft), greaterThanOrEqualTo(minimumTextContrast), reason: '$tone sobre su fondo');
          expect(_contrast(palette.inkOf(tone), palette.surface), greaterThanOrEqualTo(minimumTextContrast), reason: '$tone sobre la superficie');
        }
      });

      test('el texto de un botón de acción cumple AA sobre la acción', () {
        expect(_contrast(palette.onAction, palette.action), greaterThanOrEqualTo(minimumTextContrast));
      });

      test('el texto de las cabeceras verdes cumple AA sobre el tramo más claro del degradado', () {
        // La cabecera es la misma en los dos modos: su texto no depende de la paleta.
        expect(_contrast(palette.onHero, AppColors.backgroundStart), greaterThanOrEqualTo(minimumTextContrast));
        final secondary = _over(palette.onHero2, AppColors.backgroundStart);
        expect(_contrast(secondary, AppColors.backgroundStart), greaterThanOrEqualTo(minimumTextContrast));
      });

      test('cada tono de estado tiene su propio relleno', () {
        final fills = {for (final tone in StatusTone.values) palette.fillOf(tone)};
        expect(fills.length, StatusTone.values.length, reason: 'dos estados distintos no pueden verse igual');
      });
    });
  }

  test('el modo oscuro invierte la claridad del escudo', () {
    expect(AppPalette.light.crestBackgroundLightness, greaterThan(AppPalette.light.crestForegroundLightness));
    expect(AppPalette.dark.crestBackgroundLightness, lessThan(AppPalette.dark.crestForegroundLightness));
  });

  test('lerp con t = 0 y t = 1 devuelve cada extremo', () {
    expect(AppPalette.light.lerp(AppPalette.dark, 0).bg, AppPalette.light.bg);
    expect(AppPalette.light.lerp(AppPalette.dark, 1).surface, AppPalette.dark.surface);
    final midway = AppPalette.light.lerp(AppPalette.dark, 0.5);
    expect(midway.ink, isNot(AppPalette.light.ink));
    expect(midway.ink, isNot(AppPalette.dark.ink));
  });

  group('context.palette', () {
    Future<AppPalette> paletteIn(WidgetTester tester, ThemeData theme) async {
      late AppPalette palette;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(builder: (context) {
            palette = context.palette;
            return const SizedBox();
          }),
        ),
      );
      return palette;
    }

    testWidgets('usa la paleta registrada en el tema', (tester) async {
      final custom = AppPalette.light.copyWith(bg: const Color(0xFF010203));

      expect((await paletteIn(tester, ThemeData(extensions: [custom]))).bg, const Color(0xFF010203));
    });

    testWidgets('sin paleta registrada usa la del claro si el tema es claro', (tester) async {
      expect((await paletteIn(tester, ThemeData(brightness: Brightness.light))).bg, AppPalette.light.bg);
    });

    testWidgets('sin paleta registrada usa la del oscuro si el tema es oscuro', (tester) async {
      expect((await paletteIn(tester, ThemeData(brightness: Brightness.dark))).bg, AppPalette.dark.bg);
    });
  });
}
