import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/holidays/data/models/holiday_model.dart';
import 'package:sport_platform/modules/admin/holidays/domain/holiday_error_code.dart';
import 'package:sport_platform/modules/admin/holidays/domain/holiday_list_rules.dart';
import 'package:sport_platform/modules/admin/holidays/domain/holiday_scope.dart';
import 'package:sport_platform/modules/admin/holidays/presentation/providers/holidays_notifier.dart';
import 'package:sport_platform/modules/admin/holidays/presentation/widgets/holiday_form_sheet.dart';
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

/// Descansos y feriados (`/holidays`): los días en que el calendario automático no programa partidos. Lista con búsqueda,
/// filtro (próximos, pasados, anuales) y páginas, alta, edición y borrado.
class HolidaysPage extends StatefulWidget {
  final MenuItemModel item;

  const HolidaysPage({super.key, required this.item});

  @override
  State<HolidaysPage> createState() => _HolidaysPageState();
}

class _HolidaysPageState extends State<HolidaysPage> {
  final _notifier = HolidaysNotifier();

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
    final saved = await HolidayFormSheet.show(context, onSave: (request) async => _notifier.create(request));
    if (saved && mounted) AppSnackbar.success(context, LocaleKeys.admin_common_created.tr());
  }

  Future<void> _edit(HolidayModel holiday) async {
    final saved = await HolidayFormSheet.show(context, holiday: holiday, onSave: (request) async => _notifier.update(holiday.id, request));
    if (saved && mounted) AppSnackbar.success(context, LocaleKeys.admin_common_saved.tr());
  }

  Future<void> _delete(HolidayModel holiday) async {
    final confirmed = await confirmDeletion(context, name: holiday.name, warning: LocaleKeys.admin_holidays_delete_warning.tr());
    if (!confirmed || !mounted) return;
    await runAdminAction(
      context,
      () => _notifier.delete(holiday.id),
      successMessage: LocaleKeys.admin_common_deleted.tr(),
      errorMessage: _explainDeleteFailure,
      errorFallbackKey: LocaleKeys.admin_common_delete_error,
    );
  }

  String _explainDeleteFailure(AdminFailure failure) {
    final known = failure.firstOf(HolidayErrorCode.values, (code) => code.apiCode);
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
    final isFilteredEmpty = _notifier.total == 0 && _notifier.hasAnyHoliday;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
          child: AppSearchField(hint: LocaleKeys.admin_holidays_search_hint.tr(), onChanged: _notifier.search),
        ),
        if (_notifier.hasAnyHoliday) _buildScopeChips(),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: _notifier.total == 0,
            emptyState: isFilteredEmpty
                ? AdminAsyncBody.empty(icon: Icons.search_off, title: LocaleKeys.admin_common_no_results.tr(), subtitle: LocaleKeys.admin_common_no_results_hint.tr())
                : AdminAsyncBody.empty(
                    icon: Icons.event_busy_outlined,
                    title: LocaleKeys.admin_holidays_empty_title.tr(),
                    subtitle: LocaleKeys.admin_holidays_empty_subtitle.tr(),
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

  Widget _buildScopeChips() {
    final counts = _notifier.scopeCounts;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: FilterChips<HolidayScope>(
        selected: _notifier.scope,
        onSelected: _notifier.filterBy,
        items: [for (final scope in HolidayScope.values) FilterChipItem(value: scope, label: scope.translationKey.tr(), count: counts[scope])],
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
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
            child: Text(LocaleKeys.admin_holidays_hint.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
          ),
          for (final row in _notifier.pageRows)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
              child: _buildRow(row),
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

  Widget _buildRow(HolidayRow row) {
    final holiday = row.holiday;
    return AdminRowCard(
      title: holiday.name,
      details: [
        formatHolidaySpan(row.shownSpan, context.locale.languageCode),
        LocaleKeys.admin_holidays_days_count.tr(namedArgs: {'count': '${row.dayCount}'}),
      ],
      badges: [
        StatusPill(
          label: (holiday.recurring ? LocaleKeys.admin_holidays_repeats_yearly : LocaleKeys.admin_holidays_repeats_once).tr(),
          tone: holiday.recurring ? StatusTone.info : StatusTone.mute,
        ),
        if (row.isPast) StatusPill(label: LocaleKeys.admin_holidays_past.tr(), tone: StatusTone.mute),
      ],
      onTap: () => _edit(holiday),
      actions: [
        AdminRowAction(icon: Icons.edit_outlined, label: LocaleKeys.admin_common_edit.tr(), onTap: () => _edit(holiday)),
        AdminRowAction(icon: Icons.delete_outline, label: LocaleKeys.admin_common_delete.tr(), isDestructive: true, onTap: () => _delete(holiday)),
      ],
    );
  }
}
