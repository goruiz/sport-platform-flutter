import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_rules.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/format_structure.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/tiebreaker_criterion.dart';

/// Un formato de evento: cómo se juega (su estructura) y las reglas que esa estructura usa.
class EventFormatModel {
  final String id;
  final String name;
  final String? description;

  /// Null en los formatos de la plataforma (los 31 predefinidos, que usan todas las organizaciones) y en los del propietario.
  final String? organizationId;

  /// Null en un formato anterior a las reglas: sigue funcionando, pero no tiene ninguna hasta que alguien lo edite.
  final FormatStructure? structure;
  final FormatRules rules;

  const EventFormatModel({
    required this.id,
    required this.name,
    this.description,
    this.organizationId,
    this.structure,
    this.rules = FormatRules.none,
  });

  factory EventFormatModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'formato de evento');
    return EventFormatModel(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      description: reader.optionalString('description'),
      organizationId: reader.optionalString('organizationId'),
      structure: FormatStructure.fromApi(reader.optionalString('structure')),
      rules: _readRules(json, reader),
    );
  }

  static FormatRules _readRules(Map<String, dynamic> json, JsonReader reader) {
    final tiebreakers = json['tiebreakers'];
    return FormatRules(
      roundTrip: _optionalBool(json['roundTrip']),
      pointsForWin: reader.optionalInt('pointsForWin'),
      pointsForDraw: reader.optionalInt('pointsForDraw'),
      pointsForLoss: reader.optionalInt('pointsForLoss'),
      // Un criterio que esta versión no conoce se descarta en vez de romper la lista.
      tiebreakers: tiebreakers is List
          ? tiebreakers.map((value) => TiebreakerCriterion.fromApi(value?.toString())).whereType<TiebreakerCriterion>().toList()
          : null,
      swissRounds: reader.optionalInt('swissRounds'),
      groupCount: reader.optionalInt('groupCount'),
      teamsAdvancingPerGroup: reader.optionalInt('teamsAdvancingPerGroup'),
      playoffTeams: reader.optionalInt('playoffTeams'),
      knockoutRoundTrip: _optionalBool(json['knockoutRoundTrip']),
      thirdPlaceMatch: _optionalBool(json['thirdPlaceMatch']),
      grandFinalReset: _optionalBool(json['grandFinalReset']),
    );
  }

  /// Un booleano que puede faltar: `null` quiere decir «esta regla no aplica», no «falso».
  static bool? _optionalBool(Object? value) => value is bool ? value : null;
}
