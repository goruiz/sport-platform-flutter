import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/menus/data/datasource/menus_service.dart';
import 'package:sport_platform/modules/admin/menus/data/models/menu_node.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';

class MenusNotifier extends ChangeNotifier {
  final MenusService _service;

  MenusNotifier({MenusService? service}) : _service = service ?? MenusService();

  List<MenuNode> _tree = const [];
  bool _isLoading = true;
  bool _isWorking = false;
  AdminFailure? _loadFailure;
  AdminFailure? _actionFailure;
  int _request = 0;
  bool _disposed = false;

  List<MenuNode> get tree => _tree;
  bool get isLoading => _isLoading;
  bool get isWorking => _isWorking;
  AdminFailure? get loadFailure => _loadFailure;
  AdminFailure? get actionFailure => _actionFailure;

  Future<void> load() async {
    final request = ++_request;
    _isLoading = true;
    _loadFailure = null;
    _notify();
    try {
      final tree = await _service.getTree();
      if (request != _request) return;
      _tree = tree;
    } catch (error, stackTrace) {
      if (request != _request) return;
      AppLogger.error('MenusNotifier.load', error, stackTrace);
      _loadFailure = AdminFailure.of(error);
    }
    _isLoading = false;
    _notify();
  }

  Future<bool> createGroup({required String name, String? parentId}) => _mutate(() async {
        await _service.create({
          'name': name.trim(),
          'idParentMenu': parentId,
          'url': null,
          'isActive': true,
        });
        _tree = await _service.getTree();
      });

  Future<bool> setActive(MenuNode node, bool active) => _mutate(() async {
        await _service.update(node.id, {'isActive': active});
        _tree = await _service.getTree();
      });

  Future<bool> remove(MenuNode node) => _mutate(() async {
        await _service.delete(node.id);
        _tree = await _service.getTree();
      });

  Future<bool> move(List<MenuNode> siblings, int index, int direction) {
    final targetIndex = index + direction;
    if (targetIndex < 0 || targetIndex >= siblings.length) return Future.value(false);
    final reordered = [...siblings];
    final moved = reordered.removeAt(index);
    reordered.insert(targetIndex, moved);
    return _mutate(() async {
      _tree = await _service.reorder(
        parentId: siblings.first.idParentMenu,
        menuIds: reordered.map((node) => node.id).toList(),
      );
    });
  }

  Future<bool> _mutate(Future<void> Function() action) async {
    if (_isWorking) return false;
    _isWorking = true;
    _actionFailure = null;
    _notify();
    try {
      await action();
      _isWorking = false;
      _notify();
      return true;
    } catch (error, stackTrace) {
      AppLogger.error('MenusNotifier._mutate', error, stackTrace);
      _actionFailure = AdminFailure.of(error);
      _isWorking = false;
      _notify();
      return false;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
