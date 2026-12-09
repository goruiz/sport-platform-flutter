import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';

/// La cabecera de la sección de un administrador en las listas del propietario: su organización (o «Del propietario» para lo
/// que no tiene) y cuántos registros tiene.
class AdminOrganizationHeader extends StatelessWidget {
  final OrganizationGroup<dynamic> group;

  const AdminOrganizationHeader({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = group.isPlatformOwners
        ? LocaleKeys.admin_common_of_platform_owner.tr()
        : (group.hasName ? group.organizationName! : LocaleKeys.admin_common_unnamed_organization.tr());
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.sm),
      child: Row(
        children: [
          Icon(group.isPlatformOwners ? Icons.person_outline : Icons.apartment, size: 18, color: palette.ink3),
          const SizedBox(width: AppSpacing.tight),
          Expanded(child: Text(label, style: AppTextStyles.overline.copyWith(color: palette.ink2))),
          Text(LocaleKeys.admin_common_count.tr(namedArgs: {'count': '${group.items.length}'}), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
        ],
      ),
    );
  }
}
