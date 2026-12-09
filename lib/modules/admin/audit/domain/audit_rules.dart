import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_filters.dart';

/// Si algo acota la lista (un filtro o la búsqueda), para ofrecer limpiarlo y redactar bien el «no hay resultados».
bool hasActiveAuditFilters(AuditFilters filters, String search) => search.trim().isNotEmpty || filters.isActive;

/// El backend rechaza un rango que termina antes de empezar, así que la pantalla lo avisa y no lo envía. Solo cuenta el día.
bool isAuditDateRangeInverted(AuditFilters filters) {
  final from = filters.from;
  final to = filters.to;
  if (from == null || to == null) return false;
  return DateTime(to.year, to.month, to.day).isBefore(DateTime(from.year, from.month, from.day));
}

/// Los parámetros de `GET /audit`: una condición que no está puesta no se envía.
Map<String, dynamic> buildAuditQuery({required int page, required int size, required String search, required AuditFilters filters}) {
  final from = filters.from;
  final to = filters.to;
  final optional = <String, String?>{
    'search': search.trim(),
    'entityType': filters.entityType?.apiCode,
    'action': filters.action?.apiCode,
    'from': from == null ? null : DateFormatters.apiDate(from),
    'to': to == null ? null : DateFormatters.apiDate(to),
    'organization': filters.organization,
  };
  return {
    'page': page,
    'size': size,
    for (final entry in optional.entries)
      if (entry.value != null && entry.value!.isNotEmpty) entry.key: entry.value,
  };
}

/// El primer día que se ofrece en los selectores de fecha: la auditoría no tiene cambios más viejos que la plataforma.
final DateTime firstSelectableAuditDay = DateTime(2020);

/// El último día que se puede elegir como «Desde»: no pasa de hoy ni de la fecha «Hasta» ya elegida (el rango no se invierte).
DateTime latestFromDay(AuditFilters filters, DateTime today) {
  final to = filters.to;
  return to != null && to.isBefore(today) ? to : today;
}

/// El primer día que se puede elegir como «Hasta»: no antes de la fecha «Desde» ya elegida.
DateTime earliestToDay(AuditFilters filters) => filters.from ?? firstSelectableAuditDay;
