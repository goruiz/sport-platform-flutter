import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/tiebreaker_criterion.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/tiebreaker_order.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// La lista de desempates por prioridad: subir, bajar y quitar cada criterio, y agregar los que faltan. Solo dibuja y avisa
/// ([onChanged]); quien la usa guarda el orden. Nunca deja un criterio repetido.
class TiebreakerOrderField extends StatelessWidget {
  final List<TiebreakerCriterion> order;
  final ValueChanged<List<TiebreakerCriterion>> onChanged;
  final String? serverError;

  const TiebreakerOrderField({super.key, required this.order, required this.onChanged, this.serverError});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final unused = listUnusedTiebreakers(order);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(LocaleKeys.admin_event_formats_form_fields_tiebreakers.tr(), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
        const SizedBox(height: AppSpacing.xs),
        Text(LocaleKeys.admin_event_formats_form_tiebreakers_hint.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
        const SizedBox(height: AppSpacing.sm),
        if (order.isEmpty)
          Text(LocaleKeys.admin_event_formats_form_tiebreakers_empty.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2))
        else
          for (var index = 0; index < order.length; index++) _buildRow(context, index),
        if (serverError != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(serverError!, style: AppTextStyles.caption.copyWith(color: palette.liveInk)),
          ),
        if (unused.isNotEmpty) _buildAddMenu(unused),
      ],
    );
  }

  Widget _buildRow(BuildContext context, int index) {
    final palette = context.palette;
    final criterion = order[index];
    final name = criterion.nameKey.tr();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            Text('${index + 1}.', style: AppTextStyles.cardTitle.copyWith(color: palette.ink3)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(name, style: AppTextStyles.body.copyWith(color: palette.ink))),
            IconButton(
              tooltip: LocaleKeys.admin_event_formats_tiebreaker_actions_move_earlier.tr(namedArgs: {'name': name}),
              onPressed: index == 0 ? null : () => onChanged(moveTiebreaker(order, criterion, TiebreakerMove.earlier)),
              icon: const Icon(Icons.arrow_upward),
            ),
            IconButton(
              tooltip: LocaleKeys.admin_event_formats_tiebreaker_actions_move_later.tr(namedArgs: {'name': name}),
              onPressed: index == order.length - 1 ? null : () => onChanged(moveTiebreaker(order, criterion, TiebreakerMove.later)),
              icon: const Icon(Icons.arrow_downward),
            ),
            IconButton(
              tooltip: LocaleKeys.admin_event_formats_tiebreaker_actions_remove.tr(namedArgs: {'name': name}),
              onPressed: () => onChanged(removeTiebreaker(order, criterion)),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }

  /// «Agregar criterio» abre un menú con solo los que faltan.
  Widget _buildAddMenu(List<TiebreakerCriterion> unused) {
    return PopupMenuButton<TiebreakerCriterion>(
      onSelected: (criterion) => onChanged(addTiebreaker(order, criterion)),
      itemBuilder: (_) => [for (final criterion in unused) PopupMenuItem(value: criterion, child: Text(criterion.nameKey.tr()))],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add),
            const SizedBox(width: AppSpacing.xs),
            Text(LocaleKeys.admin_event_formats_form_add_tiebreaker.tr()),
          ],
        ),
      ),
    );
  }
}
