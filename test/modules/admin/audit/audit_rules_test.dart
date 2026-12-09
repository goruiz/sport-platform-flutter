import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/audit/data/models/audit_entry_model.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_action.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_elapsed.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_entity_type.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_filters.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_match_event_kind.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_rules.dart';

void main() {
  group('los códigos del backend', () {
    test('se reconocen todos', () {
      expect(AuditEntityType.fromApi('MATCH_EVENT'), AuditEntityType.matchEvent);
      expect(AuditAction.fromApi('DELETED'), AuditAction.deleted);
      expect(AuditMatchEventKind.fromApi('SUBSTITUTION'), AuditMatchEventKind.substitution);
    });

    test('un código de un backend más nuevo da null, para mostrarlo tal cual', () {
      expect(AuditEntityType.fromApi('PLAYER_PHOTO'), isNull);
      expect(AuditAction.fromApi('RESTORED'), isNull);
      expect(AuditMatchEventKind.fromApi(null), isNull);
    });

    test('los 13 tipos de registro tienen su código único', () {
      expect(AuditEntityType.values.length, 13);
      expect(AuditEntityType.values.map((type) => type.apiCode).toSet().length, 13);
    });
  });

  group('AuditEntryModel', () {
    Map<String, dynamic> json({String entityType = 'TEAM', String action = 'CREATED', String? actorName = 'Ana Pérez'}) => {
          'entityType': entityType,
          'entityId': 'team-1',
          'action': action,
          'occurredAt': '2026-11-10T16:30:00',
          'actorName': actorName,
          'label': 'Halcones',
          'organizationName': null,
        };

    test('interpreta los códigos y guarda los originales', () {
      final entry = AuditEntryModel.fromJson(json(entityType: 'SOMETHING_NEW', action: 'UPDATED'));
      expect(entry.entityType, isNull);
      expect(entry.entityTypeCode, 'SOMETHING_NEW');
      expect(entry.action, AuditAction.updated);
    });

    test('la creación y un cambio posterior del mismo registro son filas distintas', () {
      final created = AuditEntryModel.fromJson(json());
      final updated = AuditEntryModel.fromJson({...json(action: 'UPDATED'), 'occurredAt': '2026-11-10T17:45:00'});
      expect(created.rowKey, isNot(updated.rowKey));
    });

    test('una cuenta eliminada no trae nombre', () {
      expect(AuditEntryModel.fromJson(json(actorName: null)).actorName, isNull);
    });
  });

  group('los filtros', () {
    test('sin ninguno ni búsqueda no hay nada activo', () {
      expect(hasActiveAuditFilters(AuditFilters.none, '  '), isFalse);
    });

    test('la búsqueda o cualquier filtro los activa', () {
      expect(hasActiveAuditFilters(AuditFilters.none, 'ana'), isTrue);
      expect(hasActiveAuditFilters(AuditFilters.none.withAction(AuditAction.created), ''), isTrue);
      expect(hasActiveAuditFilters(AuditFilters.none.withOrganization(platformOrganizationFilter), ''), isTrue);
    });

    test('quitar un filtro no toca los demás', () {
      final filters = AuditFilters.none.withEntityType(AuditEntityType.team).withAction(AuditAction.deleted).withEntityType(null);
      expect(filters.entityType, isNull);
      expect(filters.action, AuditAction.deleted);
    });

    test('un «Hasta» anterior a «Desde» es un rango invertido; el mismo día no', () {
      final from = DateTime(2026, 11, 10);
      expect(isAuditDateRangeInverted(AuditFilters(from: from, to: DateTime(2026, 11, 9))), isTrue);
      expect(isAuditDateRangeInverted(AuditFilters(from: from, to: DateTime(2026, 11, 10, 23))), isFalse);
      expect(isAuditDateRangeInverted(AuditFilters(from: from)), isFalse);
    });

    test('los selectores no dejan invertir el rango', () {
      final today = DateTime(2026, 11, 20);
      final filters = AuditFilters(from: DateTime(2026, 11, 5), to: DateTime(2026, 11, 12));
      expect(latestFromDay(filters, today), DateTime(2026, 11, 12));
      expect(latestFromDay(AuditFilters.none, today), today);
      expect(earliestToDay(filters), DateTime(2026, 11, 5));
      expect(earliestToDay(AuditFilters.none), firstSelectableAuditDay);
    });
  });

  group('buildAuditQuery', () {
    test('solo envía las condiciones puestas', () {
      expect(buildAuditQuery(page: 0, size: 20, search: '  ', filters: AuditFilters.none), {'page': 0, 'size': 20});
    });

    test('envía los códigos y los días como los espera el backend', () {
      final filters = AuditFilters(
        entityType: AuditEntityType.matchEvent,
        action: AuditAction.updated,
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 9),
        organization: platformOrganizationFilter,
      );
      expect(buildAuditQuery(page: 2, size: 20, search: ' ana perez ', filters: filters), {
        'page': 2,
        'size': 20,
        'search': 'ana perez',
        'entityType': 'MATCH_EVENT',
        'action': 'UPDATED',
        'from': '2026-11-01',
        'to': '2026-11-09',
        'organization': 'PLATFORM',
      });
    });
  });

  group('describeElapsed', () {
    final now = DateTime(2026, 11, 10, 18, 30);

    test('menos de un minuto es «ahora mismo»', () {
      expect(describeElapsed(now.subtract(const Duration(seconds: 20)), now)?.key, LocaleKeys.admin_audit_elapsed_just_now);
    });

    test('usa la unidad más grande que cabe', () {
      final minutes = describeElapsed(now.subtract(const Duration(minutes: 45)), now)!;
      final hours = describeElapsed(now.subtract(const Duration(hours: 2, minutes: 10)), now)!;
      final days = describeElapsed(now.subtract(const Duration(days: 3, hours: 5)), now)!;
      expect((minutes.key, minutes.count), (LocaleKeys.admin_audit_elapsed_minutes, 45));
      expect((hours.key, hours.count), (LocaleKeys.admin_audit_elapsed_hours, 2));
      expect((days.key, days.count), (LocaleKeys.admin_audit_elapsed_days, 3));
    });

    test('pasado un mes no dice nada: la fecha exacta basta', () {
      expect(describeElapsed(now.subtract(const Duration(days: 45)), now), isNull);
    });

    test('un cambio «del futuro» (relojes desfasados) se lee como ahora mismo', () {
      expect(describeElapsed(now.add(const Duration(minutes: 3)), now)?.key, LocaleKeys.admin_audit_elapsed_just_now);
    });
  });
}
