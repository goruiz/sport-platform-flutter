import 'package:easy_localization/easy_localization.dart';
import 'package:de_rebote/modules/admin/events/domain/match_error_codes.dart';
import 'package:de_rebote/modules/admin/shared/data/admin_failure.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_action.dart';

/// El texto de por qué el backend rechazó una acción sobre un partido: la frase de su código si lo conocemos (un resultado antes de
/// que termine, un empate que las reglas no permiten, `NOT_THE_CREATOR`…) y, si no, la genérica (sin conexión, sin permiso o
/// [fallbackKey]).
String describeMatchFailure(AdminFailure failure, {required String fallbackKey}) {
  final known = failure.firstOf(MatchErrorCode.values, (code) => code.apiCode);
  return known?.translationKey.tr() ?? describeFailure(failure, fallbackKey: fallbackKey);
}

/// Lo mismo para un evento de partido (gol, tarjeta, cambio…).
String describeMatchEventFailure(AdminFailure failure, {required String fallbackKey}) {
  final known = failure.firstOf(MatchEventErrorCode.values, (code) => code.apiCode);
  return known?.translationKey.tr() ?? describeFailure(failure, fallbackKey: fallbackKey);
}
