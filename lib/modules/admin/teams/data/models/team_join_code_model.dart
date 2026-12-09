import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/teams/domain/join_code_rules.dart';

/// El código con que un equipo deja entrar a sus jugadores desde la app sin esperar una invitación. [joinCode] es null
/// mientras el equipo no admite códigos.
class TeamJoinCodeModel {
  final String teamId;
  final String? joinCode;

  const TeamJoinCodeModel({required this.teamId, required this.joinCode});

  factory TeamJoinCodeModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'código de equipo');
    return TeamJoinCodeModel(teamId: reader.requiredString('teamId'), joinCode: reader.optionalString('joinCode'));
  }

  bool get hasCode => hasJoinCode(joinCode);
}
