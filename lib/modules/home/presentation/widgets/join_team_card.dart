import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// Lo primero que ve quien aún no tiene equipo: sin equipo no hay partidos que mostrar, así que el inicio
/// le ofrece directamente lo único que puede hacer, escribir el código que le dio su administrador.
class JoinTeamCard extends StatelessWidget {
  final VoidCallback onJoin;

  const JoinTeamCard({super.key, required this.onJoin});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      accent: context.palette.action,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: context.palette.action.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.groups_outlined, color: context.palette.onHero, size: 26),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                // La tarjeta sube sobre la cabecera verde (HeroOverlap): el título cae sobre ese verde y se lee en blanco suave.
                child: Text(LocaleKeys.mobile_teams_empty_title.tr(), style: AppTextStyles.sectionTitle.copyWith(color: context.palette.onHero)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(LocaleKeys.join_team_home_hint.tr(), style: AppTextStyles.bodyMuted.copyWith(color: context.palette.ink2)),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onJoin,
              icon: const Icon(Icons.vpn_key_outlined, size: 20),
              label: Text(LocaleKeys.join_team_title.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
