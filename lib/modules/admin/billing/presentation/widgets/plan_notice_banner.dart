import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/modules/module_urls.dart';
import 'package:sport_platform/core/routes/app_route_factory.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/data/providers/plan_access_notifier.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_notice_rules.dart';
import 'package:sport_platform/modules/admin/billing/presentation/billing_wording.dart';

/// El aviso que acompaña al organizador en cada pantalla de gestión cuando su plan ya no cubre lo que tiene: su cuenta es de
/// solo lectura, hay elementos bloqueados o el plan terminó y solo lo sostienen los días de gracia. Uno a la vez, el más
/// urgente. Lee el plan otra vez al abrirse, así que borrar lo bloqueado y volver a una pantalla lo quita.
class PlanNoticeBanner extends StatefulWidget {
  /// Hacia «Mi plan»; sin él (una pantalla que ya es «Mi plan») el aviso no ofrece el enlace.
  final bool showsMyPlanLink;

  const PlanNoticeBanner({super.key, this.showsMyPlanLink = true});

  @override
  State<PlanNoticeBanner> createState() => _PlanNoticeBannerState();
}

class _PlanNoticeBannerState extends State<PlanNoticeBanner> {
  /// Null si la app aún no tiene el plan registrado: entonces no hay nada que avisar.
  late final PlanAccessNotifier? _planAccess = getIt.isRegistered<PlanAccessNotifier>() ? getIt<PlanAccessNotifier>() : null;

  @override
  void initState() {
    super.initState();
    _planAccess?.refresh();
  }

  void _openMyPlan() {
    final item = MenuItemModel(id: ModuleUrls.myPlan, name: ModuleUrls.myPlan, translationKey: LocaleKeys.menu_admin_my_plan, url: ModuleUrls.myPlan);
    AppRouteFactory.navigateTo(context, item);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final planAccess = _planAccess;
    if (planAccess == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: planAccess,
      builder: (context, _) {
        final notice = pickPlanNotice(
          isCallerLocked: planAccess.isCallerLocked,
          lockedItemsCount: planAccess.lockedItemsCount,
          isInGrace: planAccess.isInGrace,
        );
        return notice == null ? const SizedBox.shrink() : _buildNotice(context, notice, planAccess);
      },
    );
  }

  Widget _buildNotice(BuildContext context, PlanNoticeKind notice, PlanAccessNotifier planAccess) {
    final palette = context.palette;
    final tone = notice.tone;
    final text = notice.textKey.tr(
      namedArgs: {'count': '${planAccess.lockedItemsCount}', 'date': _describeGraceEnd(planAccess, context)},
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.md),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(color: palette.softOf(tone), borderRadius: BorderRadius.circular(AppRadius.compact)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notice.titleKey.tr(), style: AppTextStyles.secondary.copyWith(color: palette.inkOf(tone), fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.xs),
            Text(text, style: AppTextStyles.secondary.copyWith(color: palette.inkOf(tone))),
            if (widget.showsMyPlanLink)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: _openMyPlan, child: Text(LocaleKeys.admin_billing_plan_lock_notice_action.tr())),
              ),
          ],
        ),
      ),
    );
  }

  /// El día en que acaba la gracia, escrito en el idioma de la persona; vacío si no se sabe.
  String _describeGraceEnd(PlanAccessNotifier planAccess, BuildContext context) {
    final graceEndsAt = planAccess.graceEndsAt;
    return graceEndsAt == null ? '' : formatLocalDate(graceEndsAt.split('T').first, context.locale.languageCode);
  }
}
