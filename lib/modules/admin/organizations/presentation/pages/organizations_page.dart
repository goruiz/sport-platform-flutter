import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/admin/organizations/data/models/organization_model.dart';
import 'package:sport_platform/modules/admin/organizations/domain/organization_error_code.dart';
import 'package:sport_platform/modules/admin/organizations/domain/organization_rules.dart';
import 'package:sport_platform/modules/admin/organizations/presentation/providers/organizations_notifier.dart';
import 'package:sport_platform/modules/admin/organizations/presentation/widgets/organization_form_sheet.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/filter_chips.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Organizaciones (`/organizations`): los clientes de la plataforma. Solo la ve el propietario (el menú no se la entrega a otro
/// y el backend responde 403 a cualquiera). Lista con búsqueda, filtro por estado y páginas, alta, edición y borrado.
class OrganizationsPage extends StatefulWidget {
  final MenuItemModel item;

  const OrganizationsPage({super.key, required this.item});

  @override
  State<OrganizationsPage> createState() => _OrganizationsPageState();
}

class _OrganizationsPageState extends State<OrganizationsPage> {
  final _notifier = OrganizationsNotifier();

  @override
  void initState() {
    super.initState();
    _notifier.load();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  /// Tras crear una organización lo siguiente es crear a su administrador (desde «Usuarios»): el aviso lo dice. Abrir esa pantalla
  /// desde aquí necesita su `MenuItemModel`, que esta pantalla no tiene.
  Future<void> _create() async {
    String? createdName;
    final saved = await OrganizationFormSheet.show(
      context,
      onSave: (request) async =>
          createdName = (await _notifier.create(request)).name,
    );
    if (saved && mounted) {
      AppSnackbar.success(
        context,
        LocaleKeys.admin_organizations_created_next_step.tr(
          namedArgs: {'name': createdName ?? ''},
        ),
      );
    }
  }

  Future<void> _edit(OrganizationModel organization) async {
    final saved = await OrganizationFormSheet.show(
      context,
      organization: organization,
      onSave: (request) async => _notifier.update(organization.id, request),
    );
    if (saved && mounted) {
      AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
    }
  }

  Future<void> _delete(OrganizationModel organization) async {
    final confirmed = await confirmDeletion(
      context,
      name: organization.name,
      warning: LocaleKeys.admin_organizations_delete_warning.tr(),
    );
    if (!confirmed || !mounted) return;
    await runAdminAction(
      context,
      () => _notifier.delete(organization.id),
      successMessage: LocaleKeys.admin_common_deleted.tr(),
      errorMessage: _explainDeleteFailure,
      errorFallbackKey: LocaleKeys.admin_common_delete_error,
    );
  }

  String _explainDeleteFailure(AdminFailure failure) {
    final known = failure.firstOf(
      OrganizationErrorCode.values,
      (code) => code.apiCode,
    );
    return known?.translationKey.tr() ??
        describeFailure(
          failure,
          fallbackKey: LocaleKeys.admin_common_delete_error,
        );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      floatingAction: FloatingActionButton(
        onPressed: _create,
        tooltip: LocaleKeys.admin_common_create.tr(),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (_, _) => _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final isFilteredEmpty =
        _notifier.total == 0 && _notifier.hasAnyOrganization;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: AppSearchField(
            hint: LocaleKeys.admin_organizations_search_hint.tr(),
            onChanged: _notifier.search,
          ),
        ),
        if (_notifier.hasAnyOrganization) _buildStatusChips(),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: _notifier.total == 0,
            emptyState: isFilteredEmpty
                ? AdminAsyncBody.empty(
                    icon: Icons.search_off,
                    title: LocaleKeys.admin_common_no_results.tr(),
                    subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
                  )
                : AdminAsyncBody.empty(
                    icon: Icons.apartment,
                    title: LocaleKeys.admin_organizations_empty_title.tr(),
                    subtitle: LocaleKeys.admin_organizations_empty_subtitle
                        .tr(),
                    onCreate: _create,
                    createLabel: LocaleKeys.admin_common_create.tr(),
                  ),
            child: _buildList(),
          ),
        ),
        if (_notifier.needsPagination) _buildPaginationBar(),
      ],
    );
  }

  Widget _buildStatusChips() {
    final counts = _notifier.statusCounts;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: FilterChips<OrganizationStatusFilter>(
        selected: _notifier.statusFilter,
        onSelected: _notifier.filterByStatus,
        items: [
          for (final filter in OrganizationStatusFilter.values)
            FilterChipItem(
              value: filter,
              label:
                  (filter.status?.translationKey ?? LocaleKeys.admin_common_all)
                      .tr(),
              count: counts[filter],
            ),
        ],
      ),
    );
  }

  Widget _buildList() {
    final palette = context.palette;
    return RefreshIndicator(
      onRefresh: _notifier.load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom * 3),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              0,
              AppSpacing.page,
              AppSpacing.sm,
            ),
            child: Text(
              LocaleKeys.admin_organizations_subtitle.tr(),
              style: AppTextStyles.caption.copyWith(color: palette.ink3),
            ),
          ),
          for (final organization in _notifier.pageItems)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.sm,
              ),
              child: _buildRow(organization),
            ),
        ],
      ),
    );
  }

  Widget _buildPaginationBar() => AdminPaginationBar(
    firstNumber: _notifier.firstNumber,
    lastNumber: _notifier.lastNumber,
    total: _notifier.total,
    hasPrevious: _notifier.hasPrevious,
    hasNext: _notifier.hasNext,
    onPrevious: _notifier.previousPage,
    onNext: _notifier.nextPage,
  );

  Widget _buildRow(OrganizationModel organization) {
    final description = organization.description;
    final createdAt = organization.createdAt;
    return AdminRowCard(
      title: organization.name,
      details: [
        if (description != null && description.isNotEmpty) description,
        if (createdAt != null)
          LocaleKeys.admin_organizations_created_on.tr(
            namedArgs: {'date': DateFormatters.date(createdAt)},
          ),
      ],
      badges: [_buildStatusPill(organization)],
      onTap: () => _edit(organization),
      actions: [
        AdminRowAction(
          icon: Icons.edit_outlined,
          label: LocaleKeys.admin_common_edit.tr(),
          onTap: () => _edit(organization),
        ),
        AdminRowAction(
          icon: Icons.delete_outline,
          label: LocaleKeys.admin_common_delete.tr(),
          isDestructive: true,
          onTap: () => _delete(organization),
        ),
      ],
    );
  }

  /// El estado conocido con su color; uno que la plataforma no define, tal como lo guardó el backend y en gris.
  Widget _buildStatusPill(OrganizationModel organization) {
    final status = statusOf(organization);
    if (status != null) {
      return StatusPill(label: status.translationKey.tr(), tone: status.tone);
    }
    return StatusPill(
      label:
          organization.status ?? LocaleKeys.admin_organizations_no_status.tr(),
      tone: StatusTone.mute,
    );
  }
}
