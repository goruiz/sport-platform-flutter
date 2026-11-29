import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_scoreboard.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// La entrada del próximo partido: arriba el evento y su estado, los dos equipos con la hora y el día; después una línea
/// de puntos con una muesca a cada lado, como la de una entrada, y abajo el lugar, cuánto falta y, si hay, lo que se
/// pueda hacer ya ([footer]: «¿Vas al partido?»). Tocar la parte de arriba abre el partido.
class TicketCard extends StatelessWidget {
  static const double _infoIconSize = 16;

  final MatchModel match;
  final String homeName;
  final String awayName;
  final String? eventName;

  /// Dónde se juega (el lugar y la cancha); sin él, esa línea no sale.
  final String? placeText;
  final VoidCallback? onTap;

  /// Lo que va debajo de la línea de puntos: normalmente el bloque de asistencia.
  final Widget? footer;

  /// El reloj; solo para la cuenta atrás. Por defecto, el del sistema.
  final DateTime? now;

  const TicketCard({
    super.key,
    required this.match,
    required this.homeName,
    required this.awayName,
    this.eventName,
    this.placeText,
    this.onTap,
    this.footer,
    this.now,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final radius = BorderRadius.circular(AppRadius.ticket);
    return Semantics(
      container: true,
      label: LocaleKeys.match_ticket_title.tr(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: radius,
          border: Border.all(color: palette.line),
          boxShadow: palette.shadowLarge,
        ),
        child: Column(
          children: [
            _buildTop(context, radius),
            CustomPaint(
              size: const Size(double.infinity, AppSizes.ticketNotch),
              painter: _PerforationPainter(lineColor: palette.line2, notchColor: palette.bg),
            ),
            _buildBottom(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTop(BuildContext context, BorderRadius radius) {
    final palette = context.palette;
    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.vertical(top: radius.topLeft),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.ticket, AppSpacing.lg, AppSpacing.ticket, AppSpacing.ticket),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      eventName ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.footnote.copyWith(color: palette.ink3, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  StatusPill.forMatch(match.status),
                ],
              ),
              const SizedBox(height: AppSpacing.control),
              MatchScoreboard(match: match, homeName: homeName, awayName: awayName),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottom(BuildContext context) {
    final palette = context.palette;
    final clock = now ?? DateTime.now();
    final showsCountdown = MatchScoreboard.hasFirmSchedule(match.status) && match.matchDate.isAfter(clock);
    final place = placeText;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.ticket, AppSpacing.control, AppSpacing.ticket, AppSpacing.ticket),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (place != null || showsCountdown)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.control,
              runSpacing: AppSpacing.tight,
              children: [
                if (place != null) _InfoLine(icon: Icons.location_on_outlined, text: place, color: palette.ink2, iconSize: _infoIconSize),
                if (showsCountdown)
                  _InfoLine(
                    icon: Icons.schedule,
                    text: _countdownText(clock),
                    color: palette.warnInk,
                    iconSize: _infoIconSize,
                    isBold: true,
                  ),
              ],
            ),
          if (footer != null) ...[
            if (place != null || showsCountdown) const SizedBox(height: AppSpacing.control),
            footer!,
          ],
        ],
      ),
    );
  }

  /// «Faltan 3 d 20 h»: lo que falta, en el idioma activo.
  String _countdownText(DateTime clock) {
    final description = MatchCountdown.until(match.matchDate, clock).description;
    return LocaleKeys.match_ticket_countdown.tr(namedArgs: {'time': description.key.tr(namedArgs: description.args)});
  }
}

/// Un icono y una línea de texto, para el lugar y la cuenta atrás.
class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final double iconSize;
  final bool isBold;

  const _InfoLine({required this.icon, required this.text, required this.color, required this.iconSize, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: color),
        const SizedBox(width: AppSpacing.tight),
        Flexible(
          child: Text(
            text,
            style: AppTextStyles.secondary.copyWith(color: color, fontWeight: isBold ? FontWeight.w700 : FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

/// La línea de puntos de una entrada y las dos muescas de sus bordes (círculos del color del fondo de la pantalla).
class _PerforationPainter extends CustomPainter {
  static const double _inset = 16;
  static const double _lineThickness = 2;
  static const double _dashLength = 6;
  static const double _dashGap = 4;

  final Color lineColor;
  final Color notchColor;

  const _PerforationPainter({required this.lineColor, required this.notchColor});

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = _lineThickness;
    var x = _inset;
    while (x < size.width - _inset) {
      final end = (x + _dashLength).clamp(0.0, size.width - _inset);
      canvas.drawLine(Offset(x, centerY), Offset(end, centerY), linePaint);
      x += _dashLength + _dashGap;
    }
    final notchPaint = Paint()..color = notchColor;
    final radius = size.height / 2;
    canvas.drawCircle(Offset(0, centerY), radius, notchPaint);
    canvas.drawCircle(Offset(size.width, centerY), radius, notchPaint);
  }

  @override
  bool shouldRepaint(_PerforationPainter oldDelegate) => oldDelegate.lineColor != lineColor || oldDelegate.notchColor != notchColor;
}
