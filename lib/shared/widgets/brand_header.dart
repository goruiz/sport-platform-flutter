import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sport_platform/core/theme/app_colors.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_system_ui.dart';

/// Cuánto espacio le deja la cabecera a lo que se solapa con ella: la entrada del próximo partido en el Inicio, la fila de
/// acciones en un partido, el panel del formulario en las pantallas de acceso, nada en una pantalla con cabecera compacta.
enum BrandHeaderVariant {
  home(AppSizes.heroBottomHome, AppSizes.heroOverlapHome),
  match(AppSizes.heroBottomMatch, AppSizes.heroOverlapMatch),
  compact(AppSizes.heroBottomCompact, 0),
  bar(AppSizes.heroBottomBar, 0),
  panel(AppSizes.heroBottomPanel, AppSizes.heroOverlapPanel);

  /// El relleno de abajo.
  final double bottomPadding;

  /// Lo que sube sobre la cabecera lo que se solapa con ella (ver [HeroOverlap]).
  final double overlap;

  const BrandHeaderVariant(this.bottomPadding, this.overlap);
}

/// La cabecera verde de la app, igual en claro y en oscuro: el degradado de la marca con dos luces suaves y las esquinas de
/// abajo redondeadas. Su contenido se pinta con los colores de cabecera (`onHero`) y la barra de estado del sistema lleva
/// iconos claros. Es el único sitio donde se pinta el degradado.
class BrandHeader extends StatelessWidget {
  /// El color de arriba de la cabecera: lo que se apoya en el borde de algo sobre ella (el contador de una campana) lo usa.
  static const Color topColor = AppColors.backgroundStart;

  final BrandHeaderVariant variant;
  final Widget child;

  const BrandHeader({super.key, this.variant = BrandHeaderVariant.compact, required this.child});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final topInset = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.onDarkBackground(palette),
      child: SizedBox(
        width: double.infinity,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.heroBottom)),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.backgroundStart, AppColors.backgroundEnd],
              ),
            ),
            child: CustomPaint(
              painter: _HeroLightsPainter(strong: palette.heroGlowStrong, soft: palette.heroGlowSoft),
              child: Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.xl, topInset + AppSpacing.md, AppSpacing.xl, variant.bottomPadding),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: palette.onHero),
                  child: IconTheme.merge(data: IconThemeData(color: palette.onHero), child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sube [child] sobre la cabecera que tiene encima (una tarjeta que se solapa con ella). El hueco de su altura queda abajo
/// del todo, donde la pantalla ya deja su margen inferior. Se envuelve todo lo que va debajo de la cabecera, no solo la
/// tarjeta, para que el resto suba con ella.
class HeroOverlap extends StatelessWidget {
  final double overlap;
  final Widget child;

  const HeroOverlap({super.key, required this.overlap, required this.child});

  @override
  Widget build(BuildContext context) => Transform.translate(offset: Offset(0, -overlap), child: child);
}

/// Las dos luces del fondo «Aire»: una a la derecha, a media altura, y otra abajo a la izquierda. Cada una es una elipse
/// que se desvanece al 70 % de su radio.
class _HeroLightsPainter extends CustomPainter {
  static const Offset _strongCenter = Offset(0.94, 0.46);
  static const Offset _strongRadii = Offset(0.70, 0.62);
  static const Offset _softCenter = Offset(0.04, 0.88);
  static const Offset _softRadii = Offset(0.62, 0.56);
  static const double _fadeStop = 0.7;

  final Color strong;
  final Color soft;

  const _HeroLightsPainter({required this.strong, required this.soft});

  @override
  void paint(Canvas canvas, Size size) {
    _paintGlow(canvas, size, color: strong, center: _strongCenter, radii: _strongRadii);
    _paintGlow(canvas, size, color: soft, center: _softCenter, radii: _softRadii);
  }

  /// Una elipse de luz centrada en una fracción del ancho y del alto, con radios que también son fracciones.
  void _paintGlow(Canvas canvas, Size size, {required Color color, required Offset center, required Offset radii}) {
    canvas.save();
    canvas.translate(center.dx * size.width, center.dy * size.height);
    canvas.scale(radii.dx * size.width, radii.dy * size.height);
    final unitCircle = Rect.fromCircle(center: Offset.zero, radius: 1);
    final shader = RadialGradient(colors: [color, color.withValues(alpha: 0)], stops: const [0, _fadeStop]).createShader(unitCircle);
    canvas.drawCircle(Offset.zero, 1, Paint()..shader = shader);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeroLightsPainter oldDelegate) => oldDelegate.strong != strong || oldDelegate.soft != soft;
}
