import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/modules/admin/categories/data/models/category_model.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_error_code.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_list_rules.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_rules.dart';
import 'package:sport_platform/modules/admin/categories/presentation/providers/categories_notifier.dart';
import 'package:sport_platform/modules/admin/categories/presentation/widgets/category_form_sheet.dart';
import 'package:sport_platform/modules/admin/categories/presentation/widgets/category_teams_sheet.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_organization_header.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';

/// Categorías (`/categories`): lista con búsqueda, alta, edición y borrado. El propietario las ve separadas por administrador.
/// Es la pantalla de referencia de las demás de gestión: notifier propio en el `State`, `AdminScreen` como marco, `AdminAsyncBody`
/// para los estados y una hoja para el formulario.
class CategoriesPage extends StatefulWidget {
  final MenuItemModel item;

  const CategoriesPage({super.key, required this.item});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final _notifier = CategoriesNotifier();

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

  Future<void> _create() async {
    final saved = await CategoryFormSheet.show(context, onSave: (request) async => _notifier.create(request));
    if (saved && mounted) _showSuccess(LocaleKeys.admin_common_created.tr());
  }

  Future<void> _edit(CategoryModel category) async {
    final saved = await CategoryFormSheet.show(context, category: category, onSave: (request) async => _notifier.update(category.id, request));
    if (saved && mounted) _showSuccess(LocaleKeys.admin_common_saved.tr());
  }

  Future<void> _delete(CategoryModel category) async {
    if (!await confirmDeletion(context, name: category.name)) return;
    if (!mounted) return;
    await runAdminAction(
      context,
      () => _notifier.delete(category.id),
      successMessage: LocaleKeys.admin_common_deleted.tr(),
      errorMessage: _explainDeleteFailure,
      errorFallbackKey: LocaleKeys.admin_common_delete_error,
    );
  }

  String _explainDeleteFailure(AdminFailure failure) {
    final known = failure.firstOf(CategoryErrorCode.values, (code) => code.apiCode);
    return known?.translationKey.tr() ?? describeFailure(failure, fallbackKey: LocaleKeys.admin_common_delete_error);
  }

  void _showSuccess(String message) => AppSnackbar.success(context, message);

  void _viewTeams(CategoryModel category) {
    CategoryTeamsSheet.show(context, categoryName: category.name, teams: teamsOfCategory(_notifier.allTeams, category.id));
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      floatingAction: FloatingActionButton(onPressed: _create, tooltip: LocaleKeys.admin_common_create.tr(), child: const Icon(Icons.add)),
      body: ListenableBuilder(listenable: _notifier, builder: (_, _) => _buildBody()),
    );
  }

  Widget _buildBody() {
    final groups = _notifier.groups;
    final isFilteredEmpty = groups.isEmpty && _notifier.hasAnyCategory;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
          child: AppSearchField(hint: LocaleKeys.admin_categories_search_hint.tr(), onChanged: _notifier.search),
        ),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: groups.isEmpty,
            emptyState: isFilteredEmpty
                ? AdminAsyncBody.empty(icon: Icons.search_off, title: LocaleKeys.admin_common_no_results.tr(), subtitle: LocaleKeys.admin_common_no_results_hint.tr())
                : AdminAsyncBody.empty(
                    icon: Icons.sell_outlined,
                    title: LocaleKeys.admin_categories_empty_title.tr(),
                    subtitle: LocaleKeys.admin_categories_empty_subtitle.tr(),
                    onCreate: _create,
                    createLabel: LocaleKeys.admin_common_create.tr(),
                  ),
            child: _buildGroups(groups),
          ),
        ),
      ],
    );
  }

  Widget _buildGroups(List<OrganizationGroup<CategoryModel>> groups) {
    // Solo el propietario ve lo de todos los administradores; el resto recibe solo lo suyo y no necesita cabeceras.
    final showHeaders = UserSession.current?.isPlatformOwner == true;
    return RefreshIndicator(
      onRefresh: _notifier.load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom * 3),
        children: [
          for (final group in groups) ...[
            if (showHeaders) AdminOrganizationHeader(group: group),
            for (final category in group.items)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                child: _buildRow(category),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(CategoryModel category) {
    final requirements = listCategoryRequirements(category).map((part) => part.key.tr(namedArgs: part.args)).join(' · ');
    final teamCount = _notifier.teamCounts[category.id] ?? 0;
    return AdminRowCard(
      title: category.name,
      details: [
        if (category.description != null && category.description!.isNotEmpty) category.description!,
        requirements.isEmpty ? LocaleKeys.admin_categories_requirements_none.tr() : requirements,
        LocaleKeys.admin_categories_teams_count.tr(namedArgs: {'count': '$teamCount'}),
      ],
      onTap: () => _edit(category),
      actions: [
        AdminRowAction(icon: Icons.edit_outlined, label: LocaleKeys.admin_common_edit.tr(), onTap: () => _edit(category)),
        AdminRowAction(icon: Icons.groups_outlined, label: LocaleKeys.admin_categories_view_teams.tr(), onTap: () => _viewTeams(category)),
        AdminRowAction(icon: Icons.delete_outline, label: LocaleKeys.admin_common_delete.tr(), isDestructive: true, onTap: () => _delete(category)),
      ],
    );
  }
}
