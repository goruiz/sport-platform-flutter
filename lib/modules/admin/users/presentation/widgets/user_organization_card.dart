import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/users/domain/user_organization_browse.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// Una opción del primer paso de la pantalla de usuarios: una organización (o las cuentas del propietario) y cuántas cuentas
/// tiene la pestaña abierta.
class UserOrganizationCard extends StatelessWidget {
  static const double _iconTileSize = 44;

  final UserOrganizationChoice choice;

  /// La clave de la cifra de la pestaña («Administradores: {count}»).
  final String figureKey;
  final VoidCallback onTap;

  const UserOrganizationCard({super.key, required this.choice, required this.figureKey, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: _iconTileSize,
            height: _iconTileSize,
            decoration: BoxDecoration(color: palette.actionSoft, borderRadius: BorderRadius.circular(AppRadius.compact)),
            child: Icon(choice.isPlatformOwners ? Icons.person_outline : Icons.business_outlined, color: palette.actionInk),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(userOrganizationChoiceLabel(choice), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                const SizedBox(height: AppSpacing.xs),
                Text(figureKey.tr(namedArgs: {'count': '${choice.accounts}'}), style: AppTextStyles.caption.copyWith(color: palette.ink2, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: palette.ink3),
        ],
      ),
    );
  }
}

/// Cómo se llama una tarjeta: el nombre de la organización o, si no tiene, las palabras fijas de su clase.
String userOrganizationChoiceLabel(UserOrganizationChoice choice) {
  if (choice.isPlatformOwners) return LocaleKeys.admin_common_of_platform_owner.tr();
  return choice.hasName ? choice.name! : LocaleKeys.admin_common_unnamed_organization.tr();
}
