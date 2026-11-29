import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/home/presentation/widgets/notification_bell.dart';
import 'package:sport_platform/modules/teams/presentation/widgets/active_team_pill.dart';
import 'package:sport_platform/shared/widgets/brand_header.dart';
import 'package:sport_platform/shared/widgets/theme_toggle_button.dart';

/// La cabecera verde del Inicio: con varios equipos, de cuál es lo que se ve (y cómo cambiarlo); la campana de invitaciones
/// y el saludo con el nombre de la persona.
class HomeHeader extends StatelessWidget {
  static const int _noonHour = 12;
  static const int _eveningHour = 18;
  static const double _nameSize = 38;

  /// La hora del saludo; solo para los tests. Por defecto, la del sistema.
  final DateTime? now;

  const HomeHeader({super.key, this.now});

  String _greeting() {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < _noonHour) return LocaleKeys.home_greeting_morning.tr();
    if (hour < _eveningHour) return LocaleKeys.home_greeting_afternoon.tr();
    return LocaleKeys.home_greeting_evening.tr();
  }

  /// El primer nombre; sin él, el nombre completo y, sin ninguno, «Campeón».
  String _name() {
    final user = UserSession.current;
    final firstName = user?.firstName?.trim() ?? '';
    if (firstName.isNotEmpty) return firstName;
    final fullName = user?.fullName.trim() ?? '';
    return fullName.isEmpty ? LocaleKeys.home_guest_name.tr() : fullName;
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return BrandHeader(
      variant: BrandHeaderVariant.home,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(child: ActiveTeamPill(onHero: true)),
              ThemeToggleButton(),
              SizedBox(width: AppSpacing.sm),
              NotificationBell(),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(_greeting(), style: AppTextStyles.bodyLarge.copyWith(color: palette.onHero2, fontWeight: FontWeight.w500)),
          Text(
            _name(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.pageTitle.copyWith(color: palette.onHero, fontSize: _nameSize, height: 1.05),
          ),
        ],
      ),
    );
  }
}
