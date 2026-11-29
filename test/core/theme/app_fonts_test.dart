import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// Las dos fuentes van como archivos de la app (nunca se piden por red): `pubspec.yaml` las declara con el nombre que
/// usa `AppFonts`, el archivo existe y trae su licencia al lado.
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();

  for (final (family, assetFile, licenseFile) in [
    (AppFonts.body, 'assets/fonts/Inter-Variable.ttf', 'assets/fonts/Inter-OFL.txt'),
    (AppFonts.display, 'assets/fonts/BricolageGrotesque-Variable.ttf', 'assets/fonts/BricolageGrotesque-OFL.txt'),
  ]) {
    test('$family está declarada en pubspec.yaml y su archivo y su licencia existen', () {
      expect(pubspec, contains('family: $family'));
      expect(pubspec, contains('asset: $assetFile'));
      expect(File(assetFile).existsSync(), isTrue, reason: assetFile);
      expect(File(licenseFile).existsSync(), isTrue, reason: licenseFile);
    });
  }

  test('la app no depende de google_fonts', () {
    expect(RegExp(r'^\s+google_fonts:', multiLine: true).hasMatch(pubspec), isFalse);
  });

  test('los estilos de texto usan una de las dos familias y ninguno baja de 12 px', () {
    final styles = [
      AppTextStyles.pageTitle, AppTextStyles.sectionTitle, AppTextStyles.cardTitle, AppTextStyles.body,
      AppTextStyles.bodyMuted, AppTextStyles.bodyLarge, AppTextStyles.caption, AppTextStyles.secondary,
      AppTextStyles.footnote, AppTextStyles.micro, AppTextStyles.overline, AppTextStyles.score, AppTextStyles.scoreLarge,
    ];
    for (final style in styles) {
      expect([AppFonts.body, AppFonts.display], contains(style.fontFamily));
      expect(style.fontSize, greaterThanOrEqualTo(12));
    }
  });

  test('los marcadores y los títulos van en Bricolage con cifras tabulares en los marcadores', () {
    for (final style in [AppTextStyles.pageTitle, AppTextStyles.sectionTitle, AppTextStyles.score, AppTextStyles.scoreLarge]) {
      expect(style.fontFamily, AppFonts.display);
    }
    expect(AppTextStyles.score.fontSize, 38);
    expect(AppTextStyles.scoreLarge.fontSize, 50);
    expect(AppTextStyles.score.fontFeatures, isNotEmpty);
    expect(AppTextStyles.cardTitle.fontFamily, AppFonts.body);
  });
}
