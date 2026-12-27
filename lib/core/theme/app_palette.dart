import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/status_tone.dart';

/// La paleta semántica de la app, una por modo (claro y oscuro). Todo color de superficie, texto, línea o estado sale de
/// aquí (`context.palette`), nunca de un valor escrito en el widget: así el modo oscuro es cambiar de paleta y no tocar
/// pantallas. Lo que es igual en los dos modos (la marca, el degradado de las cabeceras) vive en `AppColors`.
///
/// Los pares de texto sobre fondo cumplen AA (4,5:1) en los dos modos; `app_palette_test` lo comprueba.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Superficies, de la que queda más atrás a la que está más al frente.
  final Color bg;
  final Color surface;
  final Color surface2;

  /// Fondo hundido: el carril de una barra, el contenedor de un selector segmentado.
  final Color sunken;

  /// Líneas finas: el borde de una tarjeta y el de un campo o botón.
  final Color line;
  final Color line2;

  /// Texto: principal, de apoyo y terciario (fechas, lugares).
  final Color ink;
  final Color ink2;
  final Color ink3;

  /// La acción de la app (botones, elemento activo, avance). El verde es solo esto: el contenido es neutro.
  final Color action;
  final Color actionInk;
  final Color actionSoft;
  final Color onAction;

  /// Atención (aplazado, pendiente).
  final Color warn;
  final Color warnInk;
  final Color warnSoft;

  /// Urgente o en vivo (error, en juego).
  final Color live;
  final Color liveInk;
  final Color liveSoft;

  /// Informativo (por jugar, reprogramado).
  final Color info;
  final Color infoInk;
  final Color infoSoft;

  /// Bien (victoria, confirmado).
  final Color ok;

  /// Neutro (terminado, cancelado, sin dato).
  final Color mute;
  final Color muteInk;
  final Color muteSoft;

  /// Medallas del podio.
  final Color gold;
  final Color silver;
  final Color bronze;

  /// El velo detrás de un diálogo o una hoja.
  final Color overlay;

  /// Las dos luces suaves de las cabeceras verdes: la de la derecha (verde de marca) y la de abajo a la izquierda.
  final Color heroGlowStrong;
  final Color heroGlowSoft;

  /// Texto y líneas sobre las cabeceras verdes: iguales en claro y oscuro, porque la cabecera es la misma.
  final Color onHero;
  final Color onHero2;
  final Color heroVeil;
  final Color heroLine;

  /// Texto sobre un relleno de estado (la cuenta de una insignia roja) y sobre una medalla.
  final Color onFill;
  final Color onMedal;

  /// Sombras de una tarjeta y de una pieza que flota (la entrada del próximo partido, las acciones superpuestas).
  final List<BoxShadow> shadowSmall;
  final List<BoxShadow> shadowLarge;

  /// Qué tan claro es el fondo y el texto de un escudo de equipo (0 a 1): en oscuro se invierte.
  final double crestBackgroundLightness;
  final double crestForegroundLightness;

  const AppPalette({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.sunken,
    required this.line,
    required this.line2,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.action,
    required this.actionInk,
    required this.actionSoft,
    required this.onAction,
    required this.warn,
    required this.warnInk,
    required this.warnSoft,
    required this.live,
    required this.liveInk,
    required this.liveSoft,
    required this.info,
    required this.infoInk,
    required this.infoSoft,
    required this.ok,
    required this.mute,
    required this.muteInk,
    required this.muteSoft,
    required this.gold,
    required this.silver,
    required this.bronze,
    required this.overlay,
    required this.onHero,
    required this.onHero2,
    required this.heroVeil,
    required this.heroLine,
    required this.heroGlowStrong,
    required this.heroGlowSoft,
    required this.onFill,
    required this.onMedal,
    required this.shadowSmall,
    required this.shadowLarge,
    required this.crestBackgroundLightness,
    required this.crestForegroundLightness,
  });

  static const AppPalette light = AppPalette(
    bg: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFFAFAFC),
    sunken: Color(0xFFEDEFF3),
    line: Color(0xFFE5E8ED),
    line2: Color(0xFFD2D7DF),
    ink: Color(0xFF12161E),
    ink2: Color(0xFF434A58),
    ink3: Color(0xFF5E6674),
    action: Color(0xFF2E7D32),
    actionInk: Color(0xFF14501A),
    actionSoft: Color(0xFFE3F2E5),
    onAction: Color(0xFFFFFFFF),
    warn: Color(0xFFF2A21F),
    warnInk: Color(0xFF9A4A07),
    warnSoft: Color(0xFFFEF0D3),
    live: Color(0xFFE5484D),
    liveInk: Color(0xFFC0261B),
    liveSoft: Color(0xFFFDE7E5),
    info: Color(0xFF3B82D6),
    infoInk: Color(0xFF1B5CAB),
    infoSoft: Color(0xFFE2EDFA),
    ok: Color(0xFF3AA04A),
    mute: Color(0xFFA9B1BF),
    muteInk: Color(0xFF4A5262),
    muteSoft: Color(0xFFE9ECF1),
    gold: Color(0xFFC99700),
    silver: Color(0xFF8E98A8),
    bronze: Color(0xFFB5703A),
    overlay: Color.fromRGBO(8, 16, 26, 0.55),
    onHero: _onHero,
    onHero2: Color.fromRGBO(236, 245, 237, 0.74),
    heroVeil: Color.fromRGBO(236, 245, 237, 0.13),
    heroLine: Color.fromRGBO(236, 245, 237, 0.24),
    heroGlowStrong: Color.fromRGBO(76, 175, 80, 0.40),
    heroGlowSoft: Color.fromRGBO(102, 187, 106, 0.26),
    onFill: _onFill,
    onMedal: _onMedal,
    shadowSmall: [BoxShadow(color: Color.fromRGBO(16, 24, 40, 0.06), offset: Offset(0, 1), blurRadius: 2)],
    shadowLarge: [
      BoxShadow(color: Color.fromRGBO(16, 24, 40, 0.34), offset: Offset(0, 16), blurRadius: 34, spreadRadius: -16),
    ],
    crestBackgroundLightness: 0.90,
    crestForegroundLightness: 0.26,
  );

  static const AppPalette dark = AppPalette(
    bg: Color(0xFF0D1017),
    surface: Color(0xFF151922),
    surface2: Color(0xFF1A1F2A),
    sunken: Color(0xFF0A0D13),
    line: Color(0xFF232936),
    line2: Color(0xFF343C4D),
    ink: Color(0xFFECEFF4),
    ink2: Color(0xFFB4BBC9),
    ink3: Color(0xFF8F98AA),
    action: Color(0xFF4CAF50),
    actionInk: Color(0xFF8FD694),
    actionSoft: Color.fromRGBO(76, 175, 80, 0.16),
    onAction: Color(0xFF06150A),
    warn: Color(0xFFE7A02B),
    warnInk: Color(0xFFF6B24F),
    warnSoft: Color.fromRGBO(242, 162, 31, 0.15),
    live: Color(0xFFEF5A5F),
    liveInk: Color(0xFFFF8379),
    liveSoft: Color.fromRGBO(229, 72, 77, 0.17),
    info: Color(0xFF5A9BE6),
    infoInk: Color(0xFF86B8F2),
    infoSoft: Color.fromRGBO(59, 130, 214, 0.18),
    ok: Color(0xFF4CAF50),
    mute: Color(0xFF5B6577),
    muteInk: Color(0xFFAAB3C4),
    muteSoft: Color.fromRGBO(150, 160, 182, 0.15),
    gold: Color(0xFFE8B923),
    silver: Color(0xFFB4BCC9),
    bronze: Color(0xFFD08A52),
    overlay: Color.fromRGBO(2, 4, 8, 0.66),
    onHero: _onHero,
    onHero2: Color.fromRGBO(236, 245, 237, 0.74),
    heroVeil: Color.fromRGBO(236, 245, 237, 0.13),
    heroLine: Color.fromRGBO(236, 245, 237, 0.24),
    heroGlowStrong: Color.fromRGBO(76, 175, 80, 0.30),
    heroGlowSoft: Color.fromRGBO(102, 187, 106, 0.20),
    onFill: _onFill,
    onMedal: _onMedal,
    shadowSmall: [BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.4), offset: Offset(0, 1), blurRadius: 2)],
    shadowLarge: [
      BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.75), offset: Offset(0, 16), blurRadius: 34, spreadRadius: -14),
    ],
    crestBackgroundLightness: 0.22,
    crestForegroundLightness: 0.82,
  );

  static const Color _onHero = Color(0xFFECF5ED);
  static const Color _onFill = Color(0xFFFFFFFF);
  static const Color _onMedal = Color(0xFF12161E);

  /// El color del relleno de un estado (el punto de una pastilla, una barra).
  Color fillOf(StatusTone tone) => switch (tone) {
        StatusTone.ok => ok,
        StatusTone.warn => warn,
        StatusTone.live => live,
        StatusTone.info => info,
        StatusTone.mute => mute,
      };

  /// El color del texto y de los iconos de un estado, que cumple AA sobre su [softOf] y sobre [surface].
  Color inkOf(StatusTone tone) => switch (tone) {
        StatusTone.ok => actionInk,
        StatusTone.warn => warnInk,
        StatusTone.live => liveInk,
        StatusTone.info => infoInk,
        StatusTone.mute => muteInk,
      };

  /// El fondo suave de un estado (una pastilla, un aviso).
  Color softOf(StatusTone tone) => switch (tone) {
        StatusTone.ok => actionSoft,
        StatusTone.warn => warnSoft,
        StatusTone.live => liveSoft,
        StatusTone.info => infoSoft,
        StatusTone.mute => muteSoft,
      };

  @override
  AppPalette copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? sunken,
    Color? line,
    Color? line2,
    Color? ink,
    Color? ink2,
    Color? ink3,
    Color? action,
    Color? actionInk,
    Color? actionSoft,
    Color? onAction,
    Color? warn,
    Color? warnInk,
    Color? warnSoft,
    Color? live,
    Color? liveInk,
    Color? liveSoft,
    Color? info,
    Color? infoInk,
    Color? infoSoft,
    Color? ok,
    Color? mute,
    Color? muteInk,
    Color? muteSoft,
    Color? gold,
    Color? silver,
    Color? bronze,
    Color? overlay,
    Color? onHero,
    Color? onHero2,
    Color? heroVeil,
    Color? heroLine,
    Color? heroGlowStrong,
    Color? heroGlowSoft,
    Color? onFill,
    Color? onMedal,
    List<BoxShadow>? shadowSmall,
    List<BoxShadow>? shadowLarge,
    double? crestBackgroundLightness,
    double? crestForegroundLightness,
  }) {
    return AppPalette(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      sunken: sunken ?? this.sunken,
      line: line ?? this.line,
      line2: line2 ?? this.line2,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      ink3: ink3 ?? this.ink3,
      action: action ?? this.action,
      actionInk: actionInk ?? this.actionInk,
      actionSoft: actionSoft ?? this.actionSoft,
      onAction: onAction ?? this.onAction,
      warn: warn ?? this.warn,
      warnInk: warnInk ?? this.warnInk,
      warnSoft: warnSoft ?? this.warnSoft,
      live: live ?? this.live,
      liveInk: liveInk ?? this.liveInk,
      liveSoft: liveSoft ?? this.liveSoft,
      info: info ?? this.info,
      infoInk: infoInk ?? this.infoInk,
      infoSoft: infoSoft ?? this.infoSoft,
      ok: ok ?? this.ok,
      mute: mute ?? this.mute,
      muteInk: muteInk ?? this.muteInk,
      muteSoft: muteSoft ?? this.muteSoft,
      gold: gold ?? this.gold,
      silver: silver ?? this.silver,
      bronze: bronze ?? this.bronze,
      overlay: overlay ?? this.overlay,
      onHero: onHero ?? this.onHero,
      onHero2: onHero2 ?? this.onHero2,
      heroVeil: heroVeil ?? this.heroVeil,
      heroLine: heroLine ?? this.heroLine,
      heroGlowStrong: heroGlowStrong ?? this.heroGlowStrong,
      heroGlowSoft: heroGlowSoft ?? this.heroGlowSoft,
      onFill: onFill ?? this.onFill,
      onMedal: onMedal ?? this.onMedal,
      shadowSmall: shadowSmall ?? this.shadowSmall,
      shadowLarge: shadowLarge ?? this.shadowLarge,
      crestBackgroundLightness: crestBackgroundLightness ?? this.crestBackgroundLightness,
      crestForegroundLightness: crestForegroundLightness ?? this.crestForegroundLightness,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color from, Color to) => Color.lerp(from, to, t)!;
    return AppPalette(
      bg: mix(bg, other.bg),
      surface: mix(surface, other.surface),
      surface2: mix(surface2, other.surface2),
      sunken: mix(sunken, other.sunken),
      line: mix(line, other.line),
      line2: mix(line2, other.line2),
      ink: mix(ink, other.ink),
      ink2: mix(ink2, other.ink2),
      ink3: mix(ink3, other.ink3),
      action: mix(action, other.action),
      actionInk: mix(actionInk, other.actionInk),
      actionSoft: mix(actionSoft, other.actionSoft),
      onAction: mix(onAction, other.onAction),
      warn: mix(warn, other.warn),
      warnInk: mix(warnInk, other.warnInk),
      warnSoft: mix(warnSoft, other.warnSoft),
      live: mix(live, other.live),
      liveInk: mix(liveInk, other.liveInk),
      liveSoft: mix(liveSoft, other.liveSoft),
      info: mix(info, other.info),
      infoInk: mix(infoInk, other.infoInk),
      infoSoft: mix(infoSoft, other.infoSoft),
      ok: mix(ok, other.ok),
      mute: mix(mute, other.mute),
      muteInk: mix(muteInk, other.muteInk),
      muteSoft: mix(muteSoft, other.muteSoft),
      gold: mix(gold, other.gold),
      silver: mix(silver, other.silver),
      bronze: mix(bronze, other.bronze),
      overlay: mix(overlay, other.overlay),
      onHero: mix(onHero, other.onHero),
      onHero2: mix(onHero2, other.onHero2),
      heroVeil: mix(heroVeil, other.heroVeil),
      heroLine: mix(heroLine, other.heroLine),
      heroGlowStrong: mix(heroGlowStrong, other.heroGlowStrong),
      heroGlowSoft: mix(heroGlowSoft, other.heroGlowSoft),
      onFill: mix(onFill, other.onFill),
      onMedal: mix(onMedal, other.onMedal),
      shadowSmall: BoxShadow.lerpList(shadowSmall, other.shadowSmall, t)!,
      shadowLarge: BoxShadow.lerpList(shadowLarge, other.shadowLarge, t)!,
      crestBackgroundLightness: _lerpDouble(crestBackgroundLightness, other.crestBackgroundLightness, t),
      crestForegroundLightness: _lerpDouble(crestForegroundLightness, other.crestForegroundLightness, t),
    );
  }

  static double _lerpDouble(double from, double to, double t) => from + (to - from) * t;
}

/// `context.palette`: la paleta del modo activo. En un árbol sin el tema de la app (un test con un `MaterialApp`
/// pelado) cae en la paleta que corresponde al brillo del tema que haya.
extension AppPaletteContext on BuildContext {
  AppPalette get palette {
    final theme = Theme.of(this);
    final registered = theme.extension<AppPalette>();
    if (registered != null) return registered;
    return theme.brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  }
}
