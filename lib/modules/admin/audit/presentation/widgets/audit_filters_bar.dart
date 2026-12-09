import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_action.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_entity_type.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_filters.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_rules.dart';
import 'package:sport_platform/modules/admin/audit/presentation/providers/audit_notifier.dart';
import 'package:sport_platform/modules/admin/audit/presentation/widgets/audit_filter_chip.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';

/// La búsqueda y los filtros de la auditoría: un campo de texto y una fila de fichas (administrador solo para el
/// propietario, tipo, acción y rango de días) que se desplaza si no caben. Cada cambio se lo dice al [notifier].
class AuditFiltersBar extends StatelessWidget {
  final AuditNotifier notifier;
  final TextEditingController searchController;

  const AuditFiltersBar({super.key, required this.notifier, required this.searchController});

  AuditFilters get _filters => notifier.filters;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
          child: AppSearchField(hint: LocaleKeys.admin_audit_search_hint.tr(), controller: searchController, onChanged: notifier.search),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: Row(children: _chips(context)),
        ),
        if (notifier.isDateRangeInverted)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xs, AppSpacing.page, 0),
            child: Text(LocaleKeys.admin_audit_filters_range_inverted.tr(), style: AppTextStyles.secondary.copyWith(color: palette.liveInk)),
          ),
        if (notifier.hasActiveFilters)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: TextButton(onPressed: _clearAll, child: Text(LocaleKeys.admin_common_clear_filters.tr())),
          ),
      ],
    );
  }

  void _clearAll() {
    searchController.clear();
    notifier.clearFilters();
  }

  List<Widget> _chips(BuildContext context) {
    final chips = <Widget>[
      if (notifier.isPlatformOwner) _administratorChip(context),
      _entityTypeChip(context),
      _actionChip(context),
      _dateChip(
        context,
        label: LocaleKeys.admin_audit_filters_from.tr(),
        day: _filters.from,
        onPick: () => _pickFrom(context),
        onClear: () => notifier.changeFilters(_filters.withFrom(null)),
      ),
      _dateChip(
        context,
        label: LocaleKeys.admin_audit_filters_to.tr(),
        day: _filters.to,
        onPick: () => _pickTo(context),
        onClear: () => notifier.changeFilters(_filters.withTo(null)),
      ),
    ];
    return [
      for (var index = 0; index < chips.length; index++) ...[if (index > 0) const SizedBox(width: AppSpacing.sm), chips[index]],
    ];
  }

  Widget _administratorChip(BuildContext context) {
    final selected = _filters.organization;
    return AuditFilterChip(
      icon: Icons.apartment,
      label: selected.isEmpty ? LocaleKeys.admin_audit_filters_administrator.tr() : _administratorName(selected),
      isActive: selected.isNotEmpty,
      onTap: () => showAuditOptionSheet<String>(
        context,
        title: LocaleKeys.admin_audit_filters_administrator.tr(),
        selected: selected.isEmpty ? null : selected,
        options: [
          AuditFilterOption(value: null, label: LocaleKeys.admin_audit_filters_all_administrators.tr()),
          AuditFilterOption(value: platformOrganizationFilter, label: LocaleKeys.admin_audit_filters_platform_administrator.tr()),
          for (final administrator in notifier.administrators) AuditFilterOption(value: administrator.id, label: administrator.name),
        ],
        onSelected: (value) => notifier.changeFilters(_filters.withOrganization(value ?? '')),
      ),
      onClear: () => notifier.changeFilters(_filters.withOrganization('')),
    );
  }

  String _administratorName(String organization) {
    if (organization == platformOrganizationFilter) return LocaleKeys.admin_audit_filters_platform_administrator.tr();
    for (final administrator in notifier.administrators) {
      if (administrator.id == organization) return administrator.name;
    }
    return LocaleKeys.admin_common_unnamed_organization.tr();
  }

  Widget _entityTypeChip(BuildContext context) {
    final selected = _filters.entityType;
    return AuditFilterChip(
      label: selected == null ? LocaleKeys.admin_audit_filters_type.tr() : selected.translationKey.tr(),
      isActive: selected != null,
      onTap: () => showAuditOptionSheet<AuditEntityType>(
        context,
        title: LocaleKeys.admin_audit_filters_type.tr(),
        selected: selected,
        options: [
          AuditFilterOption(value: null, label: LocaleKeys.admin_audit_filters_all_types.tr()),
          for (final type in AuditEntityType.values) AuditFilterOption(value: type, label: type.translationKey.tr()),
        ],
        onSelected: (value) => notifier.changeFilters(_filters.withEntityType(value)),
      ),
      onClear: () => notifier.changeFilters(_filters.withEntityType(null)),
    );
  }

  Widget _actionChip(BuildContext context) {
    final selected = _filters.action;
    return AuditFilterChip(
      label: selected == null ? LocaleKeys.admin_audit_filters_action.tr() : selected.translationKey.tr(),
      isActive: selected != null,
      onTap: () => showAuditOptionSheet<AuditAction>(
        context,
        title: LocaleKeys.admin_audit_filters_action.tr(),
        selected: selected,
        options: [
          AuditFilterOption(value: null, label: LocaleKeys.admin_audit_filters_all_actions.tr()),
          for (final action in AuditAction.values) AuditFilterOption(value: action, label: action.translationKey.tr()),
        ],
        onSelected: (value) => notifier.changeFilters(_filters.withAction(value)),
      ),
      onClear: () => notifier.changeFilters(_filters.withAction(null)),
    );
  }

  Widget _dateChip(
    BuildContext context, {
    required String label,
    required DateTime? day,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    final languageCode = context.locale.languageCode;
    return AuditFilterChip(
      icon: Icons.event,
      label: day == null ? label : '$label: ${DateFormat.yMMMd(languageCode).format(day)}',
      isActive: day != null,
      onTap: onPick,
      onClear: onClear,
    );
  }

  /// Los selectores acotan lo que se puede elegir (un «Desde» no pasa de «Hasta» y al revés), así que el rango no se invierte.
  Future<void> _pickFrom(BuildContext context) async {
    final today = DateTime.now();
    final latest = latestFromDay(_filters, today);
    final picked = await showDatePicker(
      context: context,
      initialDate: _filters.from ?? latest,
      firstDate: firstSelectableAuditDay,
      lastDate: latest,
      helpText: LocaleKeys.admin_audit_filters_from.tr(),
    );
    if (picked != null) notifier.changeFilters(_filters.withFrom(picked));
  }

  Future<void> _pickTo(BuildContext context) async {
    final today = DateTime.now();
    final earliest = earliestToDay(_filters);
    final picked = await showDatePicker(
      context: context,
      initialDate: _filters.to ?? today,
      firstDate: earliest,
      lastDate: today,
      helpText: LocaleKeys.admin_audit_filters_to.tr(),
    );
    if (picked != null) notifier.changeFilters(_filters.withTo(picked));
  }
}
