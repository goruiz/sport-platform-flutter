import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/audit/data/models/audit_entry_model.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_error_code.dart';
import 'package:sport_platform/modules/admin/audit/presentation/providers/audit_notifier.dart';
import 'package:sport_platform/modules/admin/audit/presentation/widgets/audit_entry_card.dart';
import 'package:sport_platform/modules/admin/audit/presentation/widgets/audit_filters_bar.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';

/// Auditoría (`/audit`): quién creó, cambió o borró cada registro y cuándo. Solo lectura, paginada por el servidor, con
/// búsqueda y filtros por tipo, acción y días. El propietario ve la de todas las organizaciones y puede elegir un
/// administrador; un administrador ve solo la suya (lo decide el backend).
class AdminAuditPage extends StatefulWidget {
  final MenuItemModel item;

  const AdminAuditPage({super.key, required this.item});

  @override
  State<AdminAuditPage> createState() => _AdminAuditPageState();
}

class _AdminAuditPageState extends State<AdminAuditPage> {
  /// La lista se atenúa mientras llega la página pedida, igual que la barra de paginación.
  static const double _busyOpacity = 0.5;

  late final AuditNotifier _notifier = AuditNotifier(isPlatformOwner: UserSession.current?.isPlatformOwner == true);
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notifier.start();
  }

  @override
  void dispose() {
    _notifier.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Un código de filtro rechazado se explica con nuestro texto; lo demás con el genérico de la pantalla.
  String _explainLoadFailure(AdminFailure failure) {
    final known = failure.firstOf(AuditErrorCode.values, (code) => code.apiCode);
    return known?.translationKey.tr() ?? describeFailure(failure, fallbackKey: LocaleKeys.admin_audit_errors_load);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      headerAction: IconButton(tooltip: LocaleKeys.admin_audit_refresh.tr(), onPressed: () => _notifier.reload(), icon: const Icon(Icons.refresh)),
      body: ListenableBuilder(listenable: _notifier, builder: (_, _) => _buildBody()),
    );
  }

  Widget _buildBody() {
    final page = _notifier.page;
    final failure = _notifier.loadFailure;
    return Column(
      children: [
        AuditFiltersBar(notifier: _notifier, searchController: _searchController),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading && page == null,
            errorMessage: failure == null ? null : _explainLoadFailure(failure),
            onRetry: _notifier.reload,
            isEmpty: page == null || page.isEmpty,
            emptyState: AdminAsyncBody.empty(
              icon: Icons.history,
              title: _notifier.hasActiveFilters ? LocaleKeys.admin_common_no_results.tr() : LocaleKeys.admin_audit_empty.tr(),
              subtitle: _notifier.hasActiveFilters ? LocaleKeys.admin_audit_empty_filtered.tr() : LocaleKeys.admin_audit_hint.tr(),
            ),
            child: _buildList(page?.content ?? const []),
          ),
        ),
        if (page != null && !page.isEmpty)
          AdminPaginationBar(
            firstNumber: page.firstNumber,
            lastNumber: page.lastNumber,
            total: page.totalElements,
            hasPrevious: page.hasPrevious,
            hasNext: page.hasNext,
            isBusy: _notifier.isLoading,
            onPrevious: () => _notifier.goToPage(page.page - 1),
            onNext: () => _notifier.goToPage(page.page + 1),
          ),
      ],
    );
  }

  Widget _buildList(List<AuditEntryModel> entries) {
    final showOrganization = _notifier.isPlatformOwner;
    return RefreshIndicator(
      onRefresh: _notifier.reload,
      child: Opacity(
        opacity: _notifier.isLoading ? _busyOpacity : 1,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.listBottom),
          children: [
            _ScopeNotice(showsEveryOrganization: showOrganization),
            const SizedBox(height: AppSpacing.md),
            for (final entry in entries) ...[
              AuditEntryCard(entry: entry, now: _notifier.loadedAt, showOrganization: showOrganization),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lo que se está viendo (todas las organizaciones o la propia) y la aclaración de que esto no es un historial completo.
class _ScopeNotice extends StatelessWidget {
  final bool showsEveryOrganization;

  const _ScopeNotice({required this.showsEveryOrganization});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: palette.ink3),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (showsEveryOrganization ? LocaleKeys.admin_audit_scope_all : LocaleKeys.admin_audit_scope_own).tr(),
                  style: AppTextStyles.secondary.copyWith(color: palette.ink, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(LocaleKeys.admin_audit_hint.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
