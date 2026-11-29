import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/theme/app_colors.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/crest_tone.dart';

void main() {
  group('hueOf', () {
    test('el mismo nombre da siempre el mismo matiz', () {
      expect(CrestTone.hueOf('Los Halcones'), CrestTone.hueOf('Los Halcones'));
    });

    test('el matiz es uno de los ocho de la paleta de escudos', () {
      const hues = {123, 210, 21, 291, 186, 337, 47, 200};
      for (final name in ['Los Halcones', 'Tigres', 'Águilas', 'Real Norte', 'Deportivo Sur', 'X', '']) {
        expect(hues, contains(CrestTone.hueOf(name)), reason: name);
      }
    });

    test('equipos distintos suelen tener matices distintos', () {
      final hues = {for (final name in ['Los Halcones', 'Tigres', 'Águilas', 'Real Norte', 'Deportivo Sur']) CrestTone.hueOf(name)};
      expect(hues.length, greaterThan(1));
    });
  });

  group('of', () {
    test('en claro el fondo es suave y el texto oscuro; en oscuro, al revés', () {
      final light = CrestTone.of('Los Halcones', AppPalette.light);
      final dark = CrestTone.of('Los Halcones', AppPalette.dark);

      expect(HSLColor.fromColor(light.background).lightness, closeTo(0.90, 0.01));
      expect(HSLColor.fromColor(light.foreground).lightness, closeTo(0.26, 0.01));
      expect(HSLColor.fromColor(dark.background).lightness, closeTo(0.22, 0.01));
      expect(HSLColor.fromColor(dark.foreground).lightness, closeTo(0.82, 0.01));
    });

    test('fondo y texto comparten matiz y la saturación sale de AppColors', () {
      final tone = CrestTone.of('Tigres', AppPalette.light);
      final background = HSLColor.fromColor(tone.background);
      final foreground = HSLColor.fromColor(tone.foreground);

      expect(background.hue, closeTo(CrestTone.hueOf('Tigres'), 1));
      expect(foreground.hue, closeTo(CrestTone.hueOf('Tigres'), 1));
      expect(background.saturation, closeTo(AppColors.crestBackgroundSaturation, 0.02));
      expect(foreground.saturation, closeTo(AppColors.crestForegroundSaturation, 0.02));
    });
  });
}
