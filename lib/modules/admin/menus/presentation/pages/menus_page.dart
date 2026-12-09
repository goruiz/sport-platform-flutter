import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/modules/admin/menus/data/models/menu_node.dart';
import 'package:sport_platform/modules/admin/menus/presentation/providers/menus_notifier.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_async_body.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_delete.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_screen.dart';
import 'package:sport_platform/shared/widgets/app_card.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';

class MenusPage extends StatefulWidget {
  final MenuItemModel item;

  const MenusPage({super.key, required this.item});

  @override
  State<MenusPage> createState() => _MenusPageState();
}

class _MenusPageState extends State<MenusPage> {
  final _notifier = MenusNotifier();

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

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AdminScreen(
      item: widget.item,
      headerAction: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: LocaleKeys.admin_common_create.tr(),
            onPressed: _notifier.isLoading || _notifier.isWorking
                ? null
                : () => _createGroup(),
            icon: const Icon(Icons.create_new_folder_outlined),
          ),
          IconButton(
            tooltip: LocaleKeys.admin_common_retry.tr(),
            onPressed: _notifier.isLoading || _notifier.isWorking
                ? null
                : _notifier.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (_, _) => _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final tree = _notifier.tree;
    final failure = _notifier.loadFailure;
    return Column(
      children: [
        if (_notifier.actionFailure case final actionFailure?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              0,
            ),
            child: AppCard(
              child: Text(
                describeFailure(
                  actionFailure,
                  fallbackKey: LocaleKeys.admin_common_save_error,
                ),
                style: TextStyle(color: context.palette.liveInk),
              ),
            ),
          ),
        Expanded(
          child: AdminAsyncBody(
            isLoading: _notifier.isLoading && tree.isEmpty,
            errorMessage: failure == null
                ? null
                : describeFailure(
                    failure,
                    fallbackKey: LocaleKeys.admin_common_load_error,
                  ),
            onRetry: _notifier.load,
            isEmpty: tree.isEmpty,
            emptyState: AdminAsyncBody.empty(
              icon: Icons.menu,
              title: LocaleKeys.admin_common_no_results.tr(),
              subtitle: LocaleKeys.admin_common_no_results_hint.tr(),
              onCreate: _notifier.isWorking ? null : () => _createGroup(),
              createLabel: LocaleKeys.admin_common_create.tr(),
            ),
            child: RefreshIndicator(
              onRefresh: _notifier.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.listBottom,
                ),
                children: [
                  for (var index = 0; index < tree.length; index++)
                    _buildNode(tree[index], tree, index, 0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNode(
    MenuNode node,
    List<MenuNode> siblings,
    int index,
    int depth,
  ) {
    final palette = context.palette;
    final title = Row(
      children: [
        Expanded(child: Text(node.name)),
        if (node.isGroup)
          IconButton(
            tooltip: LocaleKeys.admin_common_create.tr(),
            onPressed: _notifier.isWorking
                ? null
                : () => _createGroup(parentId: node.id),
            icon: const Icon(Icons.create_new_folder_outlined),
          ),
        IconButton(
          tooltip: LocaleKeys.admin_common_previous_page.tr(),
          onPressed: _notifier.isWorking || index == 0
              ? null
              : () => _move(siblings, index, -1),
          icon: const Icon(Icons.arrow_upward),
        ),
        IconButton(
          tooltip: LocaleKeys.admin_common_next_page.tr(),
          onPressed: _notifier.isWorking || index == siblings.length - 1
              ? null
              : () => _move(siblings, index, 1),
          icon: const Icon(Icons.arrow_downward),
        ),
        if (!node.system)
          Semantics(
            label: node.name,
            child: Switch(
              value: node.isActive,
              onChanged: _notifier.isWorking
                  ? null
                  : (value) => _setActive(node, value),
            ),
          ),
        if (!node.system)
          IconButton(
            tooltip: LocaleKeys.admin_common_delete.tr(),
            onPressed: _notifier.isWorking ? null : () => _delete(node),
            color: palette.liveInk,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    );
    return AppCard(
      padding: EdgeInsets.zero,
      child: node.isGroup
          ? ExpansionTile(
              initiallyExpanded: true,
              title: title,
              subtitle: node.description?.isNotEmpty == true
                  ? Text(node.description!)
                  : null,
              children: [
                for (
                  var childIndex = 0;
                  childIndex < node.submenus.length;
                  childIndex++
                )
                  _buildNode(
                    node.submenus[childIndex],
                    node.submenus,
                    childIndex,
                    depth + 1,
                  ),
              ],
            )
          : ListTile(
              contentPadding: EdgeInsetsDirectional.only(
                start: depth * AppSpacing.lg,
                end: AppSpacing.sm,
              ),
              leading: Icon(MenuItemModel.iconFromString(node.icon)),
              title: Text(node.name),
              subtitle: node.description?.isNotEmpty == true
                  ? Text(node.description!)
                  : node.url == null
                  ? null
                  : Text(
                      node.url!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: LocaleKeys.admin_common_previous_page.tr(),
                    onPressed: _notifier.isWorking || index == 0
                        ? null
                        : () => _move(siblings, index, -1),
                    icon: const Icon(Icons.arrow_upward),
                  ),
                  IconButton(
                    tooltip: LocaleKeys.admin_common_next_page.tr(),
                    onPressed:
                        _notifier.isWorking || index == siblings.length - 1
                        ? null
                        : () => _move(siblings, index, 1),
                    icon: const Icon(Icons.arrow_downward),
                  ),
                  if (!node.system)
                    Semantics(
                      label: node.name,
                      child: Switch(
                        value: node.isActive,
                        onChanged: _notifier.isWorking
                            ? null
                            : (value) => _setActive(node, value),
                      ),
                    ),
                  if (!node.system)
                    IconButton(
                      tooltip: LocaleKeys.admin_common_delete.tr(),
                      onPressed: _notifier.isWorking
                          ? null
                          : () => _delete(node),
                      color: palette.liveInk,
                      icon: const Icon(Icons.delete_outline),
                    ),
                ],
              ),
            ),
    );
  }

  Future<void> _createGroup({String? parentId}) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 255,
          decoration: InputDecoration(
            labelText: LocaleKeys.admin_common_name.tr(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(LocaleKeys.admin_common_cancel.tr()),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) Navigator.pop(context, value);
            },
            child: Text(LocaleKeys.admin_common_create.tr()),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !mounted) return;
    final succeeded = await _notifier.createGroup(
      name: name,
      parentId: parentId,
    );
    if (succeeded && mounted) {
      AppSnackbar.success(context, LocaleKeys.admin_common_created.tr());
    }
  }

  Future<void> _setActive(MenuNode node, bool active) async {
    final succeeded = await _notifier.setActive(node, active);
    if (succeeded && mounted) {
      AppSnackbar.success(
        context,
        (active
                ? LocaleKeys.admin_common_active
                : LocaleKeys.admin_common_inactive)
            .tr(),
      );
    }
  }

  Future<void> _move(List<MenuNode> siblings, int index, int direction) async {
    await _notifier.move(siblings, index, direction);
  }

  Future<void> _delete(MenuNode node) async {
    if (!await confirmDeletion(context, name: node.name) || !mounted) return;
    final succeeded = await _notifier.remove(node);
    if (succeeded && mounted) {
      AppSnackbar.success(context, LocaleKeys.admin_common_deleted.tr());
    }
  }
}
