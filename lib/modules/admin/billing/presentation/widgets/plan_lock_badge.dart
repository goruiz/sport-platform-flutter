import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// La etiqueta de algo que el plan de la organización ya no cubre («Fuera de tu plan»). [hint] explica por qué, con las
/// palabras de lo que es (un administrador, un evento, un complejo, un equipo); se lee como ayuda de la etiqueta.
class PlanLockBadge extends StatelessWidget {
  final String hint;

  const PlanLockBadge({super.key, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Tooltip(message: hint, child: StatusPill(label: LocaleKeys.admin_billing_plan_lock_badge.tr(), tone: StatusTone.warn));
  }
}

/// Lo bloqueado por el plan se dibuja atenuado, igual que un evento no disponible en la lista del jugador.
class PlanLockedFade extends StatelessWidget {
  static const double _lockedOpacity = 0.55;

  final bool isLocked;
  final Widget child;

  const PlanLockedFade({super.key, required this.isLocked, required this.child});

  @override
  Widget build(BuildContext context) => isLocked ? Opacity(opacity: _lockedOpacity, child: child) : child;
}
