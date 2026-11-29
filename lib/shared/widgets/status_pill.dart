import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// La pastilla de un estado: una palabra (nunca solo un color) sobre el fondo suave de su tono. El de «En vivo» lleva un
/// punto que parpadea, salvo que la persona haya pedido reducir el movimiento. Sobre una cabecera verde ([onHero]) se
/// pinta con el velo claro de la cabecera.
class StatusPill extends StatelessWidget {
  static const double _dotSize = 7;
  static const Duration _blinkPeriod = Duration(milliseconds: 1100);

  final String label;
  final StatusTone tone;
  final bool onHero;

  /// Con punto o sin él. Por defecto solo lo lleva el tono `live`, el de lo que está pasando ahora.
  final bool? showDot;

  const StatusPill({super.key, required this.label, required this.tone, this.onHero = false, this.showDot});

  /// La pastilla del estado de un partido («Por jugar», «En vivo», «Aplazado»…).
  factory StatusPill.forMatch(MatchStatus status, {Key? key, bool onHero = false}) =>
      StatusPill(key: key, label: status.label.tr(), tone: status.tone, onHero: onHero);

  /// La pastilla del estado de un evento (`ACTIVE`, `UPCOMING`, `FINISHED`, `CANCELLED`); uno desconocido se escribe tal
  /// cual y en gris.
  factory StatusPill.forEvent(String status, {Key? key, bool onHero = false}) {
    const knownStatuses = {'ACTIVE', 'UPCOMING', 'FINISHED', 'CANCELLED'};
    final code = status.toUpperCase();
    return StatusPill(
      key: key,
      onHero: onHero,
      label: knownStatuses.contains(code) ? 'events.status_${code.toLowerCase()}'.tr() : status,
      tone: switch (code) {
        'ACTIVE' => StatusTone.ok,
        // Distinto del verde de «en curso»: dos estados distintos no pueden verse igual.
        'UPCOMING' => StatusTone.info,
        'CANCELLED' => StatusTone.live,
        _ => StatusTone.mute,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textColor = onHero ? palette.onHero : palette.inkOf(tone);
    final dotColor = onHero && tone != StatusTone.live ? palette.onHero : palette.fillOf(tone);
    final hasDot = showDot ?? tone == StatusTone.live;
    return Container(
      height: AppSizes.statusPill,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.snug),
      decoration: BoxDecoration(
        color: onHero ? palette.heroVeil : palette.softOf(tone),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: onHero ? Border.all(color: palette.heroLine) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasDot) ...[
            _Dot(color: dotColor, blinks: tone == StatusTone.live, period: _blinkPeriod, size: _dotSize),
            const SizedBox(width: AppSpacing.tight),
          ],
          // En un sitio angosto o con el texto grande, la palabra se corta con «…» en vez de desbordar la pastilla.
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.footnote.copyWith(color: textColor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// El punto de una pastilla; el de lo que pasa ahora parpadea y se queda quieto si se pidió reducir el movimiento.
class _Dot extends StatefulWidget {
  final Color color;
  final bool blinks;
  final Duration period;
  final double size;

  const _Dot({required this.color, required this.blinks, required this.period, required this.size});

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shouldBlink = widget.blinks && !MediaQuery.disableAnimationsOf(context);
    if (shouldBlink && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!shouldBlink && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
    );
    if (!widget.blinks) return dot;
    return FadeTransition(opacity: Tween<double>(begin: 1, end: 0.4).animate(_controller), child: dot);
  }
}
