import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/utils/app_logger.dart';

/// Un reporte que se pide al servidor solo cuando se elige su vista, una sola vez, y que falla sin romper las otras vistas.
class OnDemandReport<T> extends ChangeNotifier {
  final Future<T> Function() _read;

  OnDemandReport(this._read);

  T? _data;
  bool _isLoading = false;
  bool _hasFailed = false;

  T? get data => _data;
  bool get isLoading => _isLoading;
  bool get hasFailed => _hasFailed;

  /// Lo pide si aún no se pidió (o si falló la vez anterior).
  Future<void> ensureLoaded() async {
    if (_data != null || _isLoading) return;
    await reload();
  }

  Future<void> reload() async {
    _isLoading = true;
    _hasFailed = false;
    notifyListeners();
    try {
      _data = await _read();
    } catch (error, stackTrace) {
      AppLogger.error('OnDemandReport<$T>.reload', error, stackTrace);
      _hasFailed = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
