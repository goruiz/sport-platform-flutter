import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/services/external_launcher.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/admin/billing/presentation/plan_access_helpers.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_lock_badge.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_error_codes.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_limits.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_place.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/pages/court_agenda_page.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/providers/sport_complexes_notifier.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/widgets/complex_browse_card.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/widgets/complex_browse_trail.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/widgets/complex_form_sheet.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/widgets/court_form_sheet.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/widgets/paged_list_bar.dart';
import 'package:sport_platform/shared/widgets/app_search_field.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';

class SportComplexesPage extends StatefulWidget {
  final MenuItemModel item;

  const SportComplexesPage({super.key, required this.item});

  @override
  State<SportComplexesPage> createState() => _SportComplexesPageState();
}

class _SportComplexesPageState extends State<SportComplexesPage> {
  final _notifier = SportComplexesNotifier();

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

  Future<void> _createComplex() async {
    String? name;
    final saved = await ComplexFormSheet.show(
      context,
      onSave: (request) async =>
          name = (await _notifier.createComplex(request)).name,
    );
    if (saved) refreshPlanAccess();
    if (saved && mounted) {
      AppSnackbar.success(
        context,
        LocaleKeys.admin_sport_complexes_messages_complex_created.tr(
          namedArgs: {'name': name ?? ''},
        ),
      );
    }
  }

  Future<void> _editComplex(ComplexModel complex) async {
    var savedName = complex.name;
    final saved = await ComplexFormSheet.show(
      context,
      complex: complex,
      onSave: (request) async =>
          savedName = (await _notifier.updateComplex(complex.id, request)).name,
    );
    if (saved && mounted) {
      AppSnackbar.success(
        context,
        LocaleKeys.admin_sport_complexes_messages_complex_updated.tr(
          namedArgs: {'name': savedName},
        ),
      );
    }
  }

  Future<void> _deleteComplex(ComplexModel complex) async {
    final courtCount = _notifier.courtCountOf(complex.id);
    if (courtCount > 0) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            LocaleKeys.admin_sport_complexes_delete_blocked_title.tr(),
          ),
          content: Text(
            LocaleKeys.admin_sport_complexes_delete_has_courts.tr(
              namedArgs: {'name': complex.name, 'count': '$courtCount'},
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(LocaleKeys.admin_common_close.tr()),
            ),
          ],
        ),
      );
      return;
    }
    final confirmed = await confirmDeletion(
      context,
      name: complex.name,
      warning: LocaleKeys.admin_sport_complexes_delete_complex_warning.tr(),
    );
    if (!confirmed || !mounted) return;
    await runAdminAction(
      context,
      () => _notifier.deleteComplex(complex.id),
      successMessage:
          LocaleKeys.admin_sport_complexes_messages_complex_deleted.tr(
            namedArgs: {'name': complex.name},
          ),
      errorMessage: (failure) => _describeComplexFailure(
        failure,
        fallbackKey: LocaleKeys.admin_common_delete_error,
      ),
      errorFallbackKey: LocaleKeys.admin_common_delete_error,
    );
  }

  Future<void> _createCourt(ComplexModel complex) async {
    await CourtFormSheet.show(
      context,
      complex: complex,
      onSave: (request) async {
        final created = await _notifier.createCourt(request);
        if (mounted) {
          AppSnackbar.success(
            context,
            LocaleKeys.admin_sport_complexes_messages_court_created.tr(
              namedArgs: {'name': created.name},
            ),
          );
        }
        return created;
      },
    );
  }

  Future<void> _editCourt(ComplexCourtModel court) async {
    final complex = _notifier.selectedPlace?.complex;
    await CourtFormSheet.show(
      context,
      court: court,
      complex: complex,
      complexes: _notifier.complexesOfSelectedPlace,
      onSave: (request) => _notifier.updateCourt(court.id, request),
    );
  }

  Future<void> _deleteCourt(ComplexCourtModel court) async {
    final confirmed = await confirmDeletion(
      context,
      name: court.name,
      warning: LocaleKeys.admin_sport_complexes_delete_court_warning.tr(),
    );
    if (!confirmed || !mounted) return;
    await runAdminAction(
      context,
      () => _notifier.deleteCourt(court.id),
      successMessage: LocaleKeys.admin_common_deleted.tr(),
      errorFallbackKey: LocaleKeys.admin_common_delete_error,
    );
  }

  Future<void> _openMap(String? url) async {
    if (url == null || !await ExternalLauncher.open(Uri.parse(url))) {
      if (mounted) {
        AppSnackbar.error(
          context,
          LocaleKeys.admin_sport_complexes_open_map_error.tr(),
        );
      }
    }
  }

  String _describeComplexFailure(
    AdminFailure failure, {
    required String fallbackKey,
  }) {
    final known = failure.firstOf(
      ComplexErrorCode.values,
      (code) => code.apiCode,
    );
    return known?.translationKey.tr() ??
        describeFailure(failure, fallbackKey: fallbackKey);
  }

  Future<void> _openAgenda(ComplexCourtModel court, {String? complexName}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourtAgendaPage(
            court: court,
            complexName: complexName,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      floatingAction: FloatingActionButton.extended(
        onPressed: _createComplex,
        icon: const Icon(Icons.add),
        label: Text(
          LocaleKeys.admin_sport_complexes_new_complex.tr(),
        ),
      ),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (_, _) => _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final level = _notifier.level;
    final steps = _notifier.browseSteps(
      rootLabel: LocaleKeys.admin_sport_complexes_browse_root.tr(),
      administratorTitle: (group) => group.isPlatformOwners
          ? LocaleKeys.admin_common_of_platform_owner.tr()
          : (group.organizationName ??
                LocaleKeys.admin_common_unnamed_organization.tr()),
      noComplexLabel: LocaleKeys.admin_sport_complexes_browse_no_complex.tr(),
    );
    final isEmpty = _notifier.hasNothingRegistered ||
        (!_notifier.isLoading &&
            _notifier.errorKey == null &&
            _notifier.hasNothingToShow);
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
            hint: LocaleKeys.admin_sport_complexes_search_hint.tr(),
            onChanged: _notifier.search,
          ),
        ),
        ComplexBrowseTrail(
          steps: steps,
          onStepSelected: _notifier.goToStep,
        ),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading,
            errorMessage: _notifier.errorKey?.tr(),
            onRetry: _notifier.load,
            isEmpty: isEmpty,
            emptyState: _notifier.hasNothingRegistered
                ? AdminAsyncBody.empty(
                    icon: Icons.location_city_outlined,
                    title: LocaleKeys.admin_sport_complexes_empty_title.tr(),
                    subtitle: LocaleKeys.admin_sport_complexes_empty_subtitle.tr(),
                    onCreate: _createComplex,
                    createLabel: LocaleKeys.admin_sport_complexes_empty_action.tr(),
                  )
                : AdminAsyncBody.empty(
                    icon: Icons.search_off,
                    title: LocaleKeys.admin_common_no_results.tr(),
                    subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
                  ),
            child: switch (level) {
              ComplexBrowseLevel.administrators => _administratorList(),
              ComplexBrowseLevel.complexes => _complexList(),
              ComplexBrowseLevel.courts => _courtList(),
            },
          ),
        ),
        if (level == ComplexBrowseLevel.complexes)
          PagedListBar(
            totalItems: _notifier.placesToPick.length,
            pageIndex: _notifier.complexesPageIndex,
            pageSize: ComplexLimits.complexesPageSize,
            onPageChanged: _notifier.goToComplexesPage,
          ),
        if (level == ComplexBrowseLevel.courts)
          PagedListBar(
            totalItems: _notifier.visibleCourts.length,
            pageIndex: _notifier.courtsPageIndex,
            pageSize: ComplexLimits.courtsPageSize,
            onPageChanged: _notifier.goToCourtsPage,
          ),
      ],
    );
  }

  Widget _administratorList() => ListView(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.page,
      0,
      AppSpacing.page,
      AppSpacing.listBottom,
    ),
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleKeys.admin_sport_complexes_browse_administrator_title.tr(),
              style: AppTextStyles.cardTitle,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              LocaleKeys.admin_sport_complexes_browse_administrator_hint.tr(),
            ),
          ],
        ),
      ),
      for (final group in _notifier.administratorGroups) ...[
        ComplexBrowseCard(
          icon: group.isPlatformOwners ? Icons.admin_panel_settings : Icons.apartment,
          title: group.isPlatformOwners
              ? LocaleKeys.admin_common_of_platform_owner.tr()
              : (group.organizationName ??
                    LocaleKeys.admin_common_unnamed_organization.tr()),
          figures: [
            LocaleKeys.admin_sport_complexes_browse_complexes_count.tr(
              namedArgs: {
                'count': '${group.items.where((place) => !place.hasNoComplex).length}',
              },
            ),
            LocaleKeys.admin_sport_complexes_browse_courts_count.tr(
              namedArgs: {
                'count': '${group.items.fold<int>(0, (total, place) => total + place.courts.length)}',
              },
            ),
          ],
          onTap: () => _notifier.pickAdministrator(group),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    ],
  );

  Widget _complexList() {
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.listBottom,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            LocaleKeys.admin_sport_complexes_browse_place_hint.tr(),
            style: AppTextStyles.caption.copyWith(color: palette.ink3),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => _createComplex(),
            icon: const Icon(Icons.add),
            label: Text(LocaleKeys.admin_sport_complexes_new_complex.tr()),
          ),
        ),
        for (final place in _notifier.complexesOfPage) ...[
          _placeCard(place),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _placeCard(ComplexPlace place) {
    final isLocked = place.complex?.isLockedByPlan ?? false;
    return PlanLockedFade(isLocked: isLocked, child: _placeRow(place, isLocked));
  }

  Widget _placeRow(ComplexPlace place, bool isLocked) {
    final complex = place.complex;
    return AdminRowCard(
      title: complex?.name ??
          LocaleKeys.admin_sport_complexes_browse_no_complex.tr(),
      details: [
        if (complex != null)
          complex.location?.isNotEmpty == true
              ? complex.location!
              : LocaleKeys.admin_sport_complexes_no_address.tr(),
        if (place.hasNoComplex)
          LocaleKeys.admin_sport_complexes_browse_no_complex_hint.tr(),
      ],
      badges: [
        if (isLocked) PlanLockBadge(hint: LocaleKeys.admin_billing_plan_lock_complexes_badge_hint.tr()),
        if (complex != null)
          _CountBadge(
            label: LocaleKeys.admin_sport_complexes_courts_count.tr(
              namedArgs: {'count': '${place.courts.length}'},
            ),
          ),
      ],
      leading: Icon(
        place.hasNoComplex ? Icons.sports : Icons.location_city,
      ),
      onTap: () => _notifier.pickPlace(place),
      actions: [
        if (complex != null) ...[
          AdminRowAction(
            icon: Icons.edit_outlined,
            label: LocaleKeys.admin_common_edit.tr(),
            onTap: () => _editComplex(complex),
            isEnabled: !isLocked,
          ),
          AdminRowAction(
            icon: Icons.delete_outline,
            label: LocaleKeys.admin_common_delete.tr(),
            onTap: () => _deleteComplex(complex),
            isDestructive: true,
          ),
          if (place.mapUrl != null)
            AdminRowAction(
              icon: Icons.map_outlined,
              label: LocaleKeys.admin_sport_complexes_view_on_map.tr(),
              onTap: () => _openMap(place.mapUrl),
            ),
        ],
      ],
    );
  }

  Widget _courtList() {
    final place = _notifier.selectedPlace;
    if (place == null) return const SizedBox.shrink();
    final complex = place.complex;
    final noSearchMatches =
        _notifier.searchTerm.trim().isNotEmpty && place.courts.isNotEmpty;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      complex?.name ??
                          LocaleKeys.admin_sport_complexes_browse_no_complex.tr(),
                      style: AppTextStyles.sectionTitle,
                    ),
                    if (complex?.location?.isNotEmpty == true)
                      Text(
                        complex!.location!,
                        style: AppTextStyles.caption.copyWith(
                          color: context.palette.ink3,
                        ),
                      ),
                  ],
                ),
              ),
              if (complex != null && place.mapUrl != null)
                IconButton(
                  tooltip: LocaleKeys.admin_sport_complexes_view_on_map.tr(),
                  onPressed: () => _openMap(place.mapUrl),
                  icon: const Icon(Icons.map_outlined),
                ),
              if (complex != null)
                IconButton(
                  tooltip: complex.isLockedByPlan ? LocaleKeys.admin_billing_plan_lock_complexes_badge_hint.tr() : LocaleKeys.admin_common_edit.tr(),
                  onPressed: complex.isLockedByPlan ? null : () => _editComplex(complex),
                  icon: const Icon(Icons.edit_outlined),
                ),
              if (complex != null)
                IconButton(
                  tooltip: LocaleKeys.admin_sport_complexes_add_court.tr(),
                  onPressed: () => _createCourt(complex),
                  icon: const Icon(Icons.add),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              complex == null
                  ? LocaleKeys.admin_sport_complexes_courts_hint_without_complex.tr()
                  : LocaleKeys.admin_sport_complexes_courts_hint.tr(),
              style: AppTextStyles.caption.copyWith(
                color: context.palette.ink3,
              ),
            ),
          ),
        ),
        Expanded(
          child: _notifier.visibleCourts.isEmpty
              ? AdminAsyncBody.empty(
                  icon: Icons.sports,
                  title: noSearchMatches
                      ? LocaleKeys.admin_sport_complexes_courts_no_matches.tr()
                      : complex == null
                      ? LocaleKeys.admin_sport_complexes_courts_no_matches.tr()
                      : LocaleKeys.admin_sport_complexes_courts_empty.tr(),
                  subtitle: '',
                  onCreate: complex == null || noSearchMatches
                      ? null
                      : () => _createCourt(complex),
                  createLabel: LocaleKeys.admin_sport_complexes_add_court.tr(),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    0,
                    AppSpacing.page,
                    AppSpacing.listBottom,
                  ),
                  children: [
                    for (final court in _notifier.courtsOfPage) ...[
                      _courtCard(court, complex),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _courtCard(ComplexCourtModel court, ComplexModel? complex) =>
      AdminRowCard(
        title: court.name,
        details: [
          if (court.location?.isNotEmpty == true) court.location!,
          if (court.description?.isNotEmpty == true) court.description!,
        ],
        onTap: () => _openAgenda(court, complexName: complex?.name),
        actions: [
          AdminRowAction(
            icon: Icons.event_note,
            label: LocaleKeys.admin_sport_complexes_courts_agenda.tr(),
            onTap: () => _openAgenda(court, complexName: complex?.name),
          ),
          AdminRowAction(
            icon: Icons.edit_outlined,
            label: LocaleKeys.admin_common_edit.tr(),
            onTap: () => _editCourt(court),
          ),
          AdminRowAction(
            icon: Icons.delete_outline,
            label: LocaleKeys.admin_common_delete.tr(),
            onTap: () => _deleteCourt(court),
            isDestructive: true,
          ),
        ],
      );
}

class _CountBadge extends StatelessWidget {
  final String label;

  const _CountBadge({required this.label});

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: AppTextStyles.caption.copyWith(color: context.palette.ink2),
  );
}
