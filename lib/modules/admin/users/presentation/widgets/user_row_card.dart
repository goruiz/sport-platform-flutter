import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_lock_badge.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_rules.dart';
import 'package:sport_platform/shared/widgets/initials_avatar.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// La fila de una cuenta: su avatar, nombre, usuario, correo y, para el propietario, su organización; una insignia si está
/// suspendida o fuera del plan (entonces va atenuada y solo se puede borrar) y el menú «⋮» con lo que se puede hacer con ella.
/// Cada acción que no aplica llega como null y no se ofrece.
class UserRowCard extends StatelessWidget {
  final AdminUserModel user;

  /// El nombre de su organización, solo para el propietario (que ve cuentas de varias); null en los demás.
  final String? organizationLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onStatistics;
  final VoidCallback? onChangeSuspension;

  const UserRowCard({
    super.key,
    required this.user,
    required this.onEdit,
    required this.onDelete,
    this.organizationLabel,
    this.onStatistics,
    this.onChangeSuspension,
  });

  @override
  Widget build(BuildContext context) {
    final fullName = buildUserFullName(user);
    final username = user.username;
    final isLocked = user.isLockedByPlan;
    return PlanLockedFade(
      isLocked: isLocked,
      child: _buildCard(fullName, username, isLocked),
    );
  }

  Widget _buildCard(String fullName, String? username, bool isLocked) {
    return AdminRowCard(
      leading: InitialsAvatar(name: buildUserAvatarName(user)),
      title: fullName.isEmpty ? LocaleKeys.admin_users_no_name.tr() : fullName,
      details: [
        if (username != null && username.isNotEmpty) username,
        user.email,
        ?organizationLabel,
      ],
      badges: [
        if (isLocked) PlanLockBadge(hint: LocaleKeys.admin_billing_plan_lock_administrators_badge_hint.tr()),
        if (user.isSuspended) StatusPill(label: LocaleKeys.admin_users_suspended.tr(), tone: StatusTone.warn),
      ],
      onTap: isLocked ? null : onEdit,
      actions: [
        if (onStatistics != null) AdminRowAction(icon: Icons.bar_chart, label: LocaleKeys.admin_users_actions_statistics.tr(), onTap: onStatistics!),
        AdminRowAction(icon: Icons.edit_outlined, label: LocaleKeys.admin_common_edit.tr(), onTap: onEdit, isEnabled: !isLocked),
        if (onChangeSuspension != null)
          AdminRowAction(
            icon: user.isSuspended ? Icons.lock_open_outlined : Icons.block,
            label: (user.isSuspended ? LocaleKeys.admin_users_actions_reactivate : LocaleKeys.admin_users_actions_suspend).tr(),
            onTap: onChangeSuspension!,
            isEnabled: !isLocked,
          ),
        AdminRowAction(icon: Icons.delete_outline, label: LocaleKeys.admin_common_delete.tr(), isDestructive: true, onTap: onDelete),
      ],
    );
  }
}
