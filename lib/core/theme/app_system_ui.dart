import 'package:flutter/services.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// Cómo se pintan los iconos de la barra de estado del sistema. Sobre las cabeceras verdes (que son iguales en claro y en
/// oscuro) los iconos son siempre claros; sobre una pantalla sin cabecera dependen del modo.
class AppSystemUi {
  static const Color _transparent = Color(0x00000000);

  /// Para una pantalla de fondo oscuro o con una cabecera verde: iconos claros.
  static SystemUiOverlayStyle onDarkBackground(AppPalette palette) => SystemUiOverlayStyle(
        statusBarColor: _transparent,
        statusBarIconBrightness: Brightness.light,
        // iOS habla del fondo de la barra, no de sus iconos: fondo oscuro.
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: palette.surface,
        systemNavigationBarIconBrightness: Brightness.light,
      );

  /// Para una pantalla de fondo claro: iconos oscuros.
  static SystemUiOverlayStyle onLightBackground(AppPalette palette) => SystemUiOverlayStyle(
        statusBarColor: _transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: palette.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
      );

  /// El estilo de una pantalla sin cabecera verde en el modo [brightness].
  static SystemUiOverlayStyle forBrightness(Brightness brightness, AppPalette palette) =>
      brightness == Brightness.dark ? onDarkBackground(palette) : onLightBackground(palette);
}
