import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_colors.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/matches/data/models/match_event_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/enums/match_event_type.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';

/// La cronología de un partido: un eje en medio con el minuto de cada cosa que pasó, los eventos del local a la izquierda y
/// los del visitante a la derecha. Cada uno lleva su icono (el balón, la tarjeta del árbitro, las flechas de un cambio), el
/// jugador y qué fue. Solo dibuja: quien la usa trae los eventos ya ordenados.
class MatchTimeline extends StatelessWidget {
  static const double _axisThickness = 2;
  static const double _minuteColumnWidth = 52;

  final MatchModel match;
  final List<MatchEventModel> events;

  /// El color sobre el que se apoya la cronología: el minuto lo pinta para «cortar» el eje detrás de él.
  final Color? backgroundColor;

  const MatchTimeline({super.key, required this.match, required this.events, this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Stack(
      children: [
        Positioned.fill(
          child: Center(child: Container(width: _axisThickness, color: palette.line2)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            children: [
              for (var index = 0; index < events.length; index++) ...[
                if (index > 0) const SizedBox(height: AppSpacing.md),
                _TimelineRow(
                  event: events[index],
                  side: timelineSideOf(events[index], match),
                  minuteColumnWidth: _minuteColumnWidth,
                  minuteBackground: backgroundColor ?? palette.bg,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final MatchEventModel event;
  final TimelineSide side;
  final double minuteColumnWidth;
  final Color minuteBackground;

  const _TimelineRow({required this.event, required this.side, required this.minuteColumnWidth, required this.minuteBackground});

  @override
  Widget build(BuildContext context) {
    final isHome = side == TimelineSide.home;
    final content = _EventContent(event: event, alignEnd: isHome);
    return Semantics(
      label: _semanticLabel(),
      child: ExcludeSemantics(
        child: Row(
          children: [
            Expanded(child: isHome ? content : const SizedBox.shrink()),
            SizedBox(width: minuteColumnWidth, child: Center(child: _MinutePill(minute: event.minute, background: minuteBackground))),
            Expanded(child: isHome ? const SizedBox.shrink() : content),
          ],
        ),
      ),
    );
  }

  String _semanticLabel() {
    final minute = event.minute == null ? '' : "${event.minute}', ";
    final type = event.type == null ? '' : '${event.type!.translationKey.tr()}: ';
    return '$minute$type${eventHeadline(event)}';
  }
}

/// El minuto, en una pastilla con borde que corta el eje.
class _MinutePill extends StatelessWidget {
  static const double _minWidth = 42;
  static const double _height = 26;
  static const double _borderWidth = 2;

  final int? minute;
  final Color background;

  const _MinutePill({required this.minute, required this.background});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      constraints: const BoxConstraints(minWidth: _minWidth),
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(_height / 2),
        border: Border.all(color: palette.line2, width: _borderWidth),
      ),
      child: Text(
        minute == null ? '–' : "$minute'",
        style: AppTextStyles.footnote.copyWith(color: palette.ink, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    );
  }
}

/// El icono, el jugador y qué fue; los del local se alinean a la derecha, pegados al eje.
class _EventContent extends StatelessWidget {
  final MatchEventModel event;
  final bool alignEnd;

  const _EventContent({required this.event, required this.alignEnd});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final type = event.type;
    final texts = Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          event.isSubstitution ? _playerOrUnknown(event.playerName, LocaleKeys.match_timeline_sub_in) : _playerOrUnknown(event.playerName, null),
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: AppTextStyles.body.copyWith(color: palette.ink, fontWeight: FontWeight.w600, height: 1.2),
        ),
        if (event.isSubstitution)
          Text(
            _playerOrUnknown(event.replacedPlayerName, LocaleKeys.match_timeline_sub_out),
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
            style: AppTextStyles.footnote.copyWith(color: palette.ink3, height: 1.25),
          )
        else if (type != null)
          Text(type.translationKey.tr(), textAlign: alignEnd ? TextAlign.end : TextAlign.start, style: AppTextStyles.footnote.copyWith(color: palette.ink3, height: 1.25)),
      ],
    );
    final icon = _EventIcon(type: type);
    return Row(
      mainAxisAlignment: alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (alignEnd) ...[Flexible(child: texts), const SizedBox(width: AppSpacing.snug), icon] else ...[icon, const SizedBox(width: AppSpacing.snug), Flexible(child: texts)],
      ],
    );
  }

  /// El nombre del jugador (o «Jugador desconocido»), dentro de [template] si la línea lleva «Entra X» o «Sale X».
  static String _playerOrUnknown(String? name, String? template) {
    final player = name ?? LocaleKeys.match_detail_unknown_player.tr();
    return template == null ? player : template.tr(namedArgs: {'player': player});
  }
}

/// El texto de una línea para quien la escucha: el jugador o, en un cambio, quién entra y quién sale.
String eventHeadline(MatchEventModel event) {
  final player = event.playerName ?? LocaleKeys.match_detail_unknown_player.tr();
  if (!event.isSubstitution) return player;
  return LocaleKeys.match_events_substitution_line.tr(namedArgs: {
    'player_in': player,
    'player_out': event.replacedPlayerName ?? LocaleKeys.match_detail_unknown_player.tr(),
  });
}

/// El círculo con el icono de lo que pasó. Las tarjetas se dibujan como la del árbitro.
class _EventIcon extends StatelessWidget {
  static const double _size = 32;
  static const double _cardWidth = 12;
  static const double _cardHeight = 17;
  static const double _cardRadius = 3;
  static const double _iconSize = 18;

  final MatchEventType? type;

  const _EventIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final eventType = type;
    final tone = eventType?.tone;
    final isCard = eventType == MatchEventType.yellowCard || eventType == MatchEventType.redCard;
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tone == null ? palette.muteSoft : palette.softOf(tone), shape: BoxShape.circle),
      child: isCard
          ? Container(
              width: _cardWidth,
              height: _cardHeight,
              decoration: BoxDecoration(
                color: eventType == MatchEventType.yellowCard ? AppColors.cardYellow : AppColors.cardRed,
                borderRadius: BorderRadius.circular(_cardRadius),
              ),
            )
          : Icon(eventType?.icon ?? Icons.help_outline, size: _iconSize, color: tone == null ? palette.muteInk : palette.inkOf(tone)),
    );
  }
}
