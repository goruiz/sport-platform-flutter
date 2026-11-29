import 'package:flutter/painting.dart';

/// Las dos familias de la app (los nombres que declara `pubspec.yaml`). Ambas son fuentes variables: Flutter pide el eje
/// `wght` según el `fontWeight` del estilo, así un solo archivo cubre todos los pesos. No fijes `fontVariations` de peso:
/// pisaría a un `copyWith(fontWeight: …)`. Bricolage sí lleva el eje de tamaño óptico (`opsz`), igual al tamaño del texto.
class AppFonts {
  /// Marcadores, horas y títulos.
  static const String display = 'BricolageGrotesque';

  /// Todo lo demás.
  static const String body = 'Inter';
}

/// Los estilos de texto de la app. Una jerarquía corta y constante: el título manda, el cuerpo se lee bien y lo
/// secundario nunca baja de 12 px. **Ninguno trae color**: el texto toma el del tema y, para uno de apoyo, se pinta con
/// `context.palette` (`ink2` para el texto de apoyo, `ink3` para fechas y lugares).
class AppTextStyles {
  /// El título de una pantalla o de una tarjeta destacada.
  static const TextStyle pageTitle = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 32,
    height: 1.05,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation.opticalSize(32)],
    letterSpacing: -0.8,
  );

  /// El título de cada sección dentro de una pantalla.
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 19,
    height: 1.15,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation.opticalSize(19)],
    letterSpacing: -0.2,
  );

  /// El título de una tarjeta o de una fila de lista.
  static const TextStyle cardTitle = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  /// Texto corrido.
  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  /// Texto corrido de apoyo (descripciones, pistas): se pinta con `ink2`.
  static const TextStyle bodyMuted = body;

  /// Texto corrido algo más grande: lo que se lee primero en una fila.
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 15,
    fontWeight: FontWeight.w400,
  );

  /// Datos secundarios: fechas, lugares, etiquetas pequeñas (`ink3`).
  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
  );

  /// Lo secundario de una fila: subtítulos y descripciones cortas (`ink2`).
  static const TextStyle secondary = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 13,
    fontWeight: FontWeight.w400,
  );

  /// Notas al pie y datos mínimos (`ink3`).
  static const TextStyle footnote = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );

  /// Lo más pequeño que se lee: el contador de una insignia, una etiqueta de un gráfico (nunca baja de 12 px).
  static const TextStyle micro = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );

  /// Rótulo en mayúsculas encima de un bloque (p. ej. «CRONOLOGÍA»): se pinta con `actionInk`.
  static const TextStyle overline = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );

  /// El marcador de un partido, la hora de una entrada. Las cifras tabulares evitan que el resultado «baile».
  static const TextStyle score = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 38,
    height: 1,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation.opticalSize(38)],
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: -0.8,
  );

  /// El marcador de la cabecera del detalle de un partido.
  static const TextStyle scoreLarge = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 50,
    height: 1,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation.opticalSize(50)],
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: -1,
  );
}
