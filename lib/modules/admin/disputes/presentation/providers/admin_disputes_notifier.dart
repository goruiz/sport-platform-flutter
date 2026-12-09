import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/disputes/data/datasource/admin_disputes_service.dart';
import 'package:sport_platform/modules/admin/disputes/data/models/admin_dispute_model.dart';
import 'package:sport_platform/modules/admin/settings/data/datasource/settings_service.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';

class AdminDisputesNotifier extends ChangeNotifier {
  static const int pageSize = 10;
  static const Duration searchPause = Duration(milliseconds: 300);

  final AdminDisputesService _service;
  final SettingsService _settingsService;

  AdminDisputesNotifier({AdminDisputesService? service, SettingsService? settingsService})
      : _service = service ?? AdminDisputesService(),
        _settingsService = settingsService ?? SettingsService();

  PageResult<AdminDisputeModel>? _page;
  AdminDisputeCounts? _counts;
  AdminDisputeStatus? _status = AdminDisputeStatus.open;
  String _search = '';
  int _pageIndex = 0;
  int _request = 0;
  int _settingsRequest = 0;
  bool _isLoading = true;
  bool? _penaltiesEnabled;
  bool _settingsResolved = false;
  AdminFailure? _loadFailure;
  AdminFailure? _countsFailure;
  AdminFailure? _settingsFailure;
  Timer? _searchTimer;
  bool _disposed = false;

  PageResult<AdminDisputeModel>? get page => _page;
  AdminDisputeCounts? get counts => _counts;
  AdminDisputeStatus? get status => _status;
  String get searchTerm => _search;
  int get pageIndex => _pageIndex;
  bool get isLoading => _isLoading;
  bool get penaltiesEnabled => _penaltiesEnabled == true;
  bool get settingsResolved => _settingsResolved;
  AdminFailure? get loadFailure => _loadFailure;
  AdminFailure? get countsFailure => _countsFailure;
  AdminFailure? get settingsFailure => _settingsFailure;

  Future<void> start() async {
    unawaited(_loadSettings());
    await reload();
  }

  Future<void> reload() async {
    final request = ++_request;
    _isLoading = true;
    _loadFailure = null;
    _notify();
    try {
      final page = await _service.getPage(
        page: _pageIndex,
        size: pageSize,
        search: _search,
        status: _status,
      );
      if (request != _request) return;
      if (page.content.isEmpty && page.page > 0) {
        _pageIndex = math.max(0, page.totalPages - 1);
        await reload();
        return;
      }
      _page = page;
      _countsFailure = null;
      try {
        _counts = await _service.getCounts(_search);
      } catch (error, stackTrace) {
        AppLogger.error('AdminDisputesNotifier._loadCounts', error, stackTrace);
        _counts = null;
        _countsFailure = AdminFailure.of(error);
      }
      if (request != _request) return;
    } catch (error, stackTrace) {
      if (request != _request) return;
      AppLogger.error('AdminDisputesNotifier.reload', error, stackTrace);
      _loadFailure = AdminFailure.of(error);
      _page = null;
    }
    _isLoading = false;
    _notify();
  }

  void search(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(searchPause, () {
      final next = text.trim();
      if (next == _search) return;
      _search = next;
      _pageIndex = 0;
      unawaited(reload());
    });
  }

  void setStatus(AdminDisputeStatus? status) {
    if (_status == status) return;
    _status = status;
    _pageIndex = 0;
    unawaited(reload());
  }

  void goToPage(int pageIndex) {
    _pageIndex = pageIndex;
    unawaited(reload());
  }

  Future<void> _loadSettings() async {
    final request = ++_settingsRequest;
    _settingsResolved = false;
    _notify();
    try {
      final settings = await _settingsService.get();
      if (request != _settingsRequest) return;
      _penaltiesEnabled = settings.values.penaltiesEnabled;
      _settingsFailure = null;
      _settingsResolved = true;
    } catch (error, stackTrace) {
      if (request != _settingsRequest) return;
      AppLogger.error('AdminDisputesNotifier._loadSettings', error, stackTrace);
      _penaltiesEnabled = false;
      _settingsFailure = AdminFailure.of(error);
      _settingsResolved = true;
    }
    _notify();
  }

  Future<void> retrySettings() => _loadSettings();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
