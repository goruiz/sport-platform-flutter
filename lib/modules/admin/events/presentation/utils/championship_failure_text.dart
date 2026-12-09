import 'package:easy_localization/easy_localization.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_refusal.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_action.dart';

/// Por qué falló una acción del campeonato: el motivo que dijo el backend si es uno conocido; si no, el aviso genérico de
/// [fallbackKey] (sin conexión, sin permiso o «no se pudo…»). Un texto libre del backend no se enseña: viene en inglés.
String describeChampionshipFailure(AdminFailure failure, {required String fallbackKey}) {
  final refusal = ChampionshipRefusal.fromCode(failure.messageCode);
  if (refusal != null) return refusal.translationKey.tr();
  return describeFailure(failure, fallbackKey: fallbackKey);
}
