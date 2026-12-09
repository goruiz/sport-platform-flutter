import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// «hace 2 h» como clave de traducción y cantidad (sin plurales: las unidades van abreviadas).
class ElapsedText {
  final String key;

  /// Null cuando la frase no lleva número («ahora mismo»).
  final int? count;

  const ElapsedText(this.key, [this.count]);
}

/// Cuánto pasó desde [moment] hasta [now], en la unidad más grande que cabe (minutos, horas o días). Pasado un mes no dice
/// nada (null): la fecha exacta que ya trae la fila es más útil que «hace 4 meses».
ElapsedText? describeElapsed(DateTime moment, DateTime now) {
  const minutesPerHour = 60;
  const hoursPerDay = 24;
  const daysPerMonth = 30;
  final elapsed = now.difference(moment);
  if (elapsed.inMinutes < 1) return const ElapsedText(LocaleKeys.admin_audit_elapsed_just_now);
  if (elapsed.inMinutes < minutesPerHour) return ElapsedText(LocaleKeys.admin_audit_elapsed_minutes, elapsed.inMinutes);
  if (elapsed.inHours < hoursPerDay) return ElapsedText(LocaleKeys.admin_audit_elapsed_hours, elapsed.inHours);
  if (elapsed.inDays < daysPerMonth) return ElapsedText(LocaleKeys.admin_audit_elapsed_days, elapsed.inDays);
  return null;
}
