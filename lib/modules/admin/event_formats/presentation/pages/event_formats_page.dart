import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/modules/admin/event_formats/data/models/event_format_model.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/event_format_error_code.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/event_format_list_rules.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_rule_summary.dart';
import 'package:sport_platform/modules/admin/event_formats/presentation/providers/event_formats_notifier.dart';
import 'package:sport_platform/modules/admin/event_formats/presentation/widgets/event_format_form_sheet.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// Formatos de evento (`/event-formats`): el catálogo de cómo se juega un evento, con las reglas de cada estructura. Lista con
/// búsqueda y páginas, alta, edición y borrado. Los formatos de la plataforma solo los cambia el propietario.
class EventFormatsPage extends StatefulWidget {
  final MenuItemModel item;

  const EventFormatsPage({super.key, required this.item});

  @override
  State<EventFormatsPage> createState() => _EventFormatsPageState();
}

class _EventFormatsPageState extends State<EventFormatsPage> {
  final _notifier = EventFormatsNotifier();

  bool get _isPlatformOwner => UserSession.current?.isPlatformOwner == true;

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
    final saved = await EventFormatFormSheet.show(context, onSave: (request) async => _notifier.create(request));
    if (saved && mounted) AppSnackbar.success(context, LocaleKeys.admin_common_created.tr());
  }

  Future<void> _edit(EventFormatModel format) async {
    final saved = await EventFormatFormSheet.show(context, format: format, onSave: (request) async => _notifier.update(format.id, request));
    if (saved && mounted) AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
  }

  Future<void> _delete(EventFormatModel format) async {
    final confirmed = await confirmDeletion(context, name: format.name, warning: LocaleKeys.admin_event_formats_delete_warning.tr());
    if (!confirmed || !mounted) return;
    await runAdminAction(
      context,
      () => _notifier.delete(format.id),
      successMessage: LocaleKeys.admin_common_deleted.tr(),
      errorMessage: _explainDeleteFailure,
      errorFallbackKey: LocaleKeys.admin_common_delete_error,
    );
  }

  String _explainDeleteFailure(AdminFailure failure) {
    final known = failure.firstOf(EventFormatErrorCode.values, (code) => code.apiCode);
    return known?.translationKey.tr() ?? describeFailure(failure, fallbackKey: LocaleKeys.admin_common_delete_error);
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
    final isFilteredEmpty = _notifier.total == 0 && _notifier.hasAnyFormat;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
          child: AppSearchField(hint: LocaleKeys.admin_event_formats_search_hint.tr(), onChanged: _notifier.search),
        ),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: _notifier.total == 0,
            emptyState: isFilteredEmpty
                ? AdminAsyncBody.empty(icon: Icons.search_off, title: LocaleKeys.admin_common_no_results.tr(), subtitle: LocaleKeys.admin_common_no_results_hint.tr())
                : AdminAsyncBody.empty(
                    icon: Icons.account_tree_outlined,
                    title: LocaleKeys.admin_event_formats_empty_title.tr(),
                    subtitle: LocaleKeys.admin_event_formats_empty_subtitle.tr(),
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

  Widget _buildList() {
    return RefreshIndicator(
      onRefresh: _notifier.load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.listBottom * 3),
        children: [
          for (final format in _notifier.pageItems)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
              child: _buildRow(format),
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

  Widget _buildRow(EventFormatModel format) {
    final canManage = canManageFormat(format, isPlatformOwner: _isPlatformOwner);
    final description = format.description;
    return AdminRowCard(
      title: format.name,
      details: [
        if (description != null && description.isNotEmpty) description,
        ..._ruleLines(format),
        // Un administrador de organización no cambia los formatos de la plataforma (el backend responde 403): se le explica.
        if (!canManage) LocaleKeys.admin_event_formats_platform_locked.tr(),
      ],
      badges: [
        if (format.structure != null) StatusPill(label: format.structure!.nameKey.tr(), tone: format.structure!.tone),
        if (isPlatformFormat(format)) StatusPill(label: LocaleKeys.admin_event_formats_platform_format.tr(), tone: StatusTone.mute),
      ],
      onTap: canManage ? () => _edit(format) : null,
      actions: canManage
          ? [
              AdminRowAction(icon: Icons.edit_outlined, label: LocaleKeys.admin_common_edit.tr(), onTap: () => _edit(format)),
              AdminRowAction(icon: Icons.delete_outline, label: LocaleKeys.admin_common_delete.tr(), isDestructive: true, onTap: () => _delete(format)),
            ]
          : const [],
    );
  }

  /// Las reglas de un formato, una línea por parte; «Sin reglas definidas» si es anterior a que existieran.
  List<String> _ruleLines(EventFormatModel format) {
    final lines = describeFormatRules(format.structure, format.rules);
    if (lines.isEmpty) return [LocaleKeys.admin_event_formats_no_rules.tr()];
    return [for (final line in lines) line.parts.map((part) => part.key.tr(namedArgs: part.args)).join(' · ')];
  }
}
