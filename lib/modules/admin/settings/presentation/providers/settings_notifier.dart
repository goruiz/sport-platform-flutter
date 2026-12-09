import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/settings/data/datasource/settings_service.dart';
import 'package:sport_platform/modules/admin/settings/data/models/settings_model.dart';
import 'package:sport_platform/modules/admin/settings/domain/setting_key.dart';
import 'package:sport_platform/modules/admin/settings/domain/settings_draft.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';

class SettingsNotifier extends ChangeNotifier {
  final SettingsService _service;

  SettingsNotifier({SettingsService? service})
    : _service = service ?? SettingsService();

  SettingsModel? _settings;
  SettingsDraft? _draft;
  bool _isLoading = true;
  bool _isSaving = false;
  AdminFailure? _loadFailure;
  AdminFailure? _saveFailure;
  int _request = 0;
  bool _disposed = false;

  SettingsModel? get settings => _settings;
  SettingsDraft? get draft => _draft;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  AdminFailure? get loadFailure => _loadFailure;
  AdminFailure? get saveFailure => _saveFailure;
  bool get hasUnsavedChanges =>
      _settings != null && _draft?.differsFrom(_settings!.values) == true;

  Future<void> load() async {
    final request = ++_request;
    _isLoading = true;
    _loadFailure = null;
    _saveFailure = null;
    _notify();
    try {
      final settings = await _service.get();
      if (request != _request) return;
      _settings = settings;
      _draft = SettingsDraft.fromValues(settings.values);
    } catch (error, stackTrace) {
      if (request != _request) return;
      AppLogger.error('SettingsNotifier.load', error, stackTrace);
      _loadFailure = AdminFailure.of(error);
    }
    _isLoading = false;
    _notify();
  }

  void updateNumber(SettingKey key, String text) {
    final draft = _draft;
    if (draft == null) return;
    _draft = draft.withNumberText(key, text);
    _saveFailure = null;
    _notify();
  }

  void updateFlag(SettingKey key, bool value) {
    final draft = _draft;
    if (draft == null) return;
    _draft = draft.withFlag(key, value);
    _saveFailure = null;
    _notify();
  }

  void discard() {
    final settings = _settings;
    if (settings == null) return;
    _draft = SettingsDraft.fromValues(settings.values);
    _saveFailure = null;
    _notify();
  }

  Future<void> save() async {
    final values = _draft?.toValues();
    if (values == null || !hasUnsavedChanges || _isSaving) return;
    _isSaving = true;
    _saveFailure = null;
    _notify();
    try {
      final saved = await _service.update(values);
      _settings = saved;
      _draft = SettingsDraft.fromValues(saved.values);
    } catch (error, stackTrace) {
      AppLogger.error('SettingsNotifier.save', error, stackTrace);
      _saveFailure = AdminFailure.of(error);
    }
    _isSaving = false;
    _notify();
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
