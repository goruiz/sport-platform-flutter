import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// El aspecto sale del tema: ningún color de superficie, de texto ni de estado se escribe en un widget. Lo que depende del
/// modo (claro u oscuro) se pide a la paleta (`context.palette`); lo que es igual en los dos, a `AppColors`.
void main() {
  /// Lo que la app tuvo cuando solo había tema oscuro: ya no existe y no debe volver a `AppColors` ni usarse.
  const retiredColors = [
    'white', 'whiteSubtle', 'inputFill', 'inputBorder', 'sheetBackground', 'primaryDark', 'warningLight', 'rescheduled',
    'podiumGold', 'podiumSilver', 'podiumBronze', 'error', 'success', 'warning', 'info', 'action',
  ];

  /// Los únicos widgets que pintan el degradado verde de las cabeceras.
  const gradientWidgets = {'lib/shared/widgets/brand_header.dart'};

  test('AppColors ya no declara los colores de la época del tema único oscuro', () {
    final source = File('lib/core/theme/app_colors.dart').readAsStringSync();
    final declared = [
      for (final name in retiredColors)
        if (RegExp('static const Color $name\\b').hasMatch(source)) name,
    ];

    expect(declared, isEmpty, reason: 'Usa context.palette (superficies, texto y estados): ${declared.join(', ')}');
  });

  test('ningún archivo usa los colores antiguos de superficie, texto y estado', () {
    final pattern = RegExp('AppColors\\.(${retiredColors.join('|')})\\b');

    expect(_findInLib(pattern), isEmpty, reason: _explain('Pide el color a context.palette', _findInLib(pattern)));
  });

  test('ningún widget escribe un color a mano', () {
    final pattern = RegExp(r'Color\(0x[0-9A-Fa-f]+\)|(?<![\w.])Colors\.(?!transparent\b)\w+');
    final offenders = _findInLib(pattern);

    expect(offenders, isEmpty, reason: _explain('Un color va en AppColors (si es igual en claro y en oscuro) o en AppPalette', offenders));
  });

  test('el degradado de las cabeceras solo lo pintan los widgets de cabecera', () {
    final pattern = RegExp(r'AppColors\.background(Start|End)\b');
    final offenders = _findInLib(pattern).where((line) => !gradientWidgets.any(line.startsWith)).toList();

    expect(offenders, isEmpty, reason: _explain('Usa BrandHeader en lugar de pintar el degradado', offenders));
  });
}

/// Los lugares de `lib/` (fuera de `core/theme`, donde viven los colores) que coinciden con [pattern].
List<String> _findInLib(RegExp pattern) {
  final matches = <String>[];
  for (final entity in Directory('lib').listSync(recursive: true)) {
    final path = entity.path.replaceAll('\\', '/');
    if (entity is! File || !path.endsWith('.dart') || path.startsWith('lib/core/theme/')) continue;
    final source = entity.readAsStringSync();
    for (final match in pattern.allMatches(source)) {
      final line = '\n'.allMatches(source.substring(0, match.start)).length + 1;
      matches.add('$path:$line  ${match.group(0)}');
    }
  }
  return matches;
}

String _explain(String rule, List<String> offenders) => '$rule. Lo incumplen:\n${offenders.map((o) => '  $o').join('\n')}';
