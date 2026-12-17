import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/domain/plan_limit_error_code.dart';
import 'package:sport_platform/modules/admin/billing/presentation/plan_access_helpers.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/billing_notice.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_error_codes.dart';
import 'package:sport_platform/modules/admin/users/domain/user_organization_browse.dart';
import 'package:sport_platform/modules/admin/users/domain/user_rules.dart';
import 'package:sport_platform/modules/admin/users/domain/user_section.dart';
import 'package:sport_platform/modules/admin/users/presentation/providers/users_notifier.dart';
import 'package:sport_platform/modules/admin/users/presentation/widgets/user_browse_bar.dart';
import 'package:sport_platform/modules/admin/users/presentation/widgets/user_form_sheet.dart';
import 'package:sport_platform/modules/admin/users/presentation/widgets/user_organization_card.dart';
import 'package:sport_platform/modules/admin/users/presentation/widgets/user_row_card.dart';
import 'package:sport_platform/modules/admin/users/presentation/widgets/user_statistics_sheet.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/confirmation_dialog.dart';
import 'package:sport_platform/shared/widgets/header_icon_button.dart';
import 'package:sport_platform/shared/widgets/scope_segmented.dart';
import 'package:sport_platform/shared/widgets/underline_tabs.dart';

/// Usuarios (`/users`): las cuentas en tres pestañas (propietarios, administradores y usuarios de la app) paginadas por el
/// servidor, con búsqueda y conteo por pestaña; alta, edición, roles, suspensión, borrado y, en la pestaña de la app, las
/// estadísticas del jugador. El propietario lee los administradores y los usuarios de la app separados por organización (una
/// tarjeta por organización y, al entrar, sus cuentas) o todos juntos.
class AdminUsersPage extends StatefulWidget {
  final MenuItemModel item;

  const AdminUsersPage({super.key, required this.item});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  late final UsersNotifier _notifier = UsersNotifier(isPlatformOwner: _viewer?.isPlatformOwner == true);

  /// La cuenta en sesión: no puede suspenderse a sí misma.
  final _viewer = UserSession.current;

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

  Future<void> _createOrEdit({AdminUserModel? user}) async {
    final result = await UserFormSheet.show(context, user: user, notifier: _notifier);
    if (result == null) return;
    refreshPlanAccess();
    if (!mounted) return;
    if (result.hasFailedRoleChanges) {
      AppSnackbar.warning(context, _describeRoleChangesFailure(result));
    } else if (result.wasCreated) {
      AppSnackbar.success(context, LocaleKeys.admin_users_messages_created.tr(namedArgs: {'email': result.user.email}));
    } else {
      AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
    }
  }

  /// Si el backend dijo por qué rechazó un rol (el plan no cubre más administradores) se explica eso; si no, cuántos cambios
  /// de rol quedaron sin aplicar.
  String _describeRoleChangesFailure(UserSaveResult result) {
    final planKey = findPlanLimitErrorKey(result.firstRoleFailure?.messageCode);
    return planKey?.tr() ?? LocaleKeys.admin_users_messages_roles_partial.tr(namedArgs: {'count': '${result.failedRoleChanges}'});
  }

  Future<void> _delete(AdminUserModel user) async {
    final confirmed = await confirmDeletion(context, name: buildUserLabel(user), warning: LocaleKeys.admin_users_delete_warning.tr());
    if (!confirmed || !mounted) return;
    await runAdminAction(
      context,
      () => _notifier.delete(user),
      successMessage: LocaleKeys.admin_common_deleted.tr(),
      errorFallbackKey: LocaleKeys.admin_users_errors_delete,
    );
  }

  /// Suspender pide confirmación (cierra las sesiones de la cuenta); reactivarla no.
  Future<void> _changeSuspension(AdminUserModel user) async {
    if (_notifier.suspensionBusyUserId != null) return;
    final willSuspend = !user.isSuspended;
    if (willSuspend && !await _confirmSuspension(user)) return;
    if (!mounted) return;
    await runAdminAction(
      context,
      () => _notifier.changeSuspension(user, suspended: willSuspend),
      successMessage: (willSuspend ? LocaleKeys.admin_users_suspension_suspended_message : LocaleKeys.admin_users_suspension_reactivated_message)
          .tr(namedArgs: {'user': buildUserLabel(user)}),
      errorMessage: _explainSuspensionFailure,
      errorFallbackKey: willSuspend ? LocaleKeys.admin_users_suspension_suspend_error : LocaleKeys.admin_users_suspension_reactivate_error,
    );
  }

  Future<bool> _confirmSuspension(AdminUserModel user) => showConfirmationDialog(
        context,
        title: LocaleKeys.admin_users_suspension_title.tr(),
        content: '${LocaleKeys.admin_users_suspension_confirm.tr(namedArgs: {'user': buildUserLabel(user)})}\n\n${LocaleKeys.admin_users_suspension_warning.tr()}',
        confirmLabel: LocaleKeys.admin_users_suspension_confirm_button.tr(),
        cancelLabel: LocaleKeys.admin_common_cancel.tr(),
      );

  /// Un motivo que conocemos se explica en el idioma de la persona; si no, el aviso genérico del que falló.
  String _explainSuspensionFailure(AdminFailure failure) {
    final known = failure.firstOf(AccountSuspensionErrorCode.values, (code) => code.apiCode);
    return known?.translationKey.tr() ?? describeFailure(failure, fallbackKey: LocaleKeys.admin_common_save_error);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      // El «+» va en la cabecera y no flotando: un botón flotante taparía el «Siguiente» de la barra de paginación.
      headerAction: ListenableBuilder(
        listenable: _notifier,
        builder: (_, _) => HeaderIconButton(icon: Icons.add, semanticLabel: _notifier.section.createKey.tr(), onTap: _createOrEdit),
      ),
      body: ListenableBuilder(listenable: _notifier, builder: (_, _) => _buildBody()),
    );
  }

  Widget _buildBody() {
    final section = _notifier.section;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
          child: AppSearchField(hint: LocaleKeys.admin_users_search_hint.tr(), onChanged: _notifier.search),
        ),
        if (_notifier.sections.length > 1) _buildTabs(),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.sm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(section.descriptionKey.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
          ),
        ),
        if (_hasAdministratorsOutsidePlan) _buildPlanNotice(),
        if (_notifier.canSplitByOrganization) _buildViewModeSwitch(),
        if (_notifier.isBrowsingByOrganization) _buildBrowseBar(),
        Expanded(child: _notifier.isChoosingOrganization ? _buildOrganizationChoices() : _buildList()),
        _buildPaginationBar(),
      ],
    );
  }

  /// Algún administrador de la página queda fuera del plan: se explica qué pasa con ellos y qué se puede hacer.
  bool get _hasAdministratorsOutsidePlan => (_notifier.page?.content ?? const <AdminUserModel>[]).any((user) => user.isLockedByPlan);

  Widget _buildPlanNotice() => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
        child: BillingNotice(message: LocaleKeys.admin_billing_plan_lock_administrators_notice.tr(), tone: StatusTone.warn),
      );

  Widget _buildViewModeSwitch() => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
        child: ScopeSegmented<UsersViewMode>(
          options: [
            ScopeOption(value: UsersViewMode.byOrganization, label: LocaleKeys.admin_users_view_mode_by_organization.tr()),
            ScopeOption(value: UsersViewMode.all, label: LocaleKeys.admin_users_view_mode_all.tr()),
          ],
          selected: _notifier.viewMode,
          onChanged: _notifier.selectViewMode,
        ),
      );

  Widget _buildBrowseBar() {
    final selection = _notifier.selectedOrganization;
    final steps = buildUserBrowseSteps(
      rootLabel: LocaleKeys.admin_users_browse_root.tr(),
      selection: selection,
      selectionLabel: selection == null ? '' : _labelOfSelection(selection),
    );
    return UserBrowseBar(steps: steps, onBack: () => _notifier.selectOrganization(null), onStepTap: _notifier.selectOrganization);
  }

  /// El nombre de la organización a la que entró el propietario, con las palabras fijas si no tiene o no se pudo leer.
  String _labelOfSelection(UserOrganizationSelection selection) {
    final id = selection.organizationId;
    return userOrganizationChoiceLabel(UserOrganizationChoice(organizationId: id, name: id == null ? null : _notifier.organizationNames[id], accounts: 0));
  }

  /// El primer paso: una tarjeta por organización, con cuántas cuentas tiene la pestaña abierta.
  Widget _buildOrganizationChoices() {
    final choices = _notifier.organizationChoices;
    return AdminAsyncBody(
      isLoading: _notifier.isLoadingOrganizations,
      errorMessage: _notifier.errorKey?.tr(),
      onRetry: _notifier.reload,
      isEmpty: choices.isEmpty,
      emptyState: _buildEmptyState(),
      child: RefreshIndicator(
        onRefresh: _notifier.reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.listBottom * 3),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(LocaleKeys.admin_users_browse_choose_hint.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
            ),
            for (final choice in choices)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: UserOrganizationCard(
                  choice: choice,
                  figureKey: _notifier.section.organizationCountKey,
                  onTap: () => _notifier.selectOrganization(UserOrganizationSelection(choice.organizationId)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final sections = _notifier.sections;
    return UnderlineTabs(
      labels: [for (final tab in sections) _tabLabel(tab)],
      selectedIndex: sections.indexOf(_notifier.section),
      onChanged: (index) => _notifier.selectSection(sections[index]),
    );
  }

  /// «Administradores · 1.234»: el número sigue al idioma y falta mientras los conteos no llegan.
  String _tabLabel(UserSection tab) {
    final count = _notifier.countOf(tab);
    final label = tab.labelKey.tr();
    return count == null ? label : '$label · ${NumberFormat.decimalPattern(context.locale.toString()).format(count)}';
  }

  Widget _buildList() {
    final page = _notifier.page;
    final rows = page?.content ?? const <AdminUserModel>[];
    return AdminAsyncBody(
      // Mientras llega la primera página (o la de otra pestaña) hay bloques grises; al cambiar de página las filas se atenúan.
      isLoading: _notifier.isLoading && page == null,
      errorMessage: _notifier.errorKey?.tr(),
      onRetry: _notifier.reload,
      isEmpty: rows.isEmpty,
      emptyState: _buildEmptyState(),
      child: RefreshIndicator(
        onRefresh: _notifier.reload,
        child: Opacity(
          opacity: _notifier.isLoading ? 0.5 : 1,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.listBottom * 3),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, index) => _buildRow(rows[index]),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final section = _notifier.section;
    final term = _notifier.appliedSearch;
    if (term.isNotEmpty) {
      return AdminAsyncBody.empty(icon: Icons.search_off, title: LocaleKeys.admin_common_no_results.tr(), subtitle: section.noMatchesKey.tr(namedArgs: {'term': term}));
    }
    return AdminAsyncBody.empty(
      icon: Icons.people_outline,
      title: section.labelKey.tr(),
      subtitle: section.emptyKey.tr(),
      onCreate: _createOrEdit,
      createLabel: section.createKey.tr(),
    );
  }

  Widget _buildRow(AdminUserModel user) {
    final section = _notifier.section;
    final canChangeSuspensionOfUser = canChangeSuspension(
      user: user,
      section: section,
      viewerId: _viewer?.id,
      viewerIsPlatformOwner: _notifier.isPlatformOwner,
    );
    return UserRowCard(
      user: user,
      organizationLabel: _showsOrganizationOnRows ? _organizationLabelOf(user) : null,
      onEdit: () => _createOrEdit(user: user),
      onDelete: () => _delete(user),
      onStatistics: section.showsStatistics ? () => UserStatisticsSheet.show(context, user) : null,
      onChangeSuspension: canChangeSuspensionOfUser ? () => _changeSuspension(user) : null,
    );
  }

  /// Dentro de una organización su nombre ya está en las migas, así que repetirlo en cada fila sobra.
  bool get _showsOrganizationOnRows => _notifier.isPlatformOwner && !(_notifier.isBrowsingByOrganization && _notifier.selectedOrganization != null);

  /// La organización de la cuenta para el propietario: su nombre, «Organización sin nombre» si no se pudo leer o «Plataforma».
  String _organizationLabelOf(AdminUserModel user) {
    final organizationId = user.organizationId;
    if (organizationId == null) return LocaleKeys.admin_users_no_organization.tr();
    return _notifier.organizationNames[organizationId] ?? LocaleKeys.admin_common_unnamed_organization.tr();
  }

  Widget _buildPaginationBar() {
    final page = _notifier.page;
    if (page == null || page.isEmpty) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: AdminPaginationBar(
        firstNumber: page.firstNumber,
        lastNumber: page.lastNumber,
        total: page.totalElements,
        hasPrevious: page.hasPrevious,
        hasNext: page.hasNext,
        onPrevious: () => _notifier.goToPage(page.page - 1),
        onNext: () => _notifier.goToPage(page.page + 1),
        isBusy: _notifier.isLoading,
      ),
    );
  }
}
