import 'package:flutter_test/flutter_test.dart';
import 'package:de_rebote/modules/admin/teams/data/datasource/admin_teams_service.dart';
import 'package:de_rebote/modules/admin/teams/presentation/providers/teams_notifier.dart';
import 'package:de_rebote/modules/teams/data/models/team_model.dart';

/// Un servidor de equipos de mentira. Lo que devuelve al leer ya no tiene a nadie bloqueado: es lo que pasa al liberar un lugar.
class _FakeTeamsService implements AdminTeamsService {
  int reads = 0;
  bool failsReading = false;

  @override
  Future<List<TeamModel>> getAll() async {
    reads++;
    if (failsReading) throw Exception('sin conexión');
    return const [TeamModel(id: 'nuevo', name: 'Nuevo')];
  }

  @override
  Future<TeamModel> create(Map<String, dynamic> request) async =>
      TeamModel(id: request['id'] as String, name: 'Equipo', isLockedByPlan: request['locked'] == true);

  @override
  Future<TeamModel> update(String id, Map<String, dynamic> request) async => TeamModel(id: id, name: 'Editado');

  @override
  Future<void> delete(String id) async {}
}

void main() {
  late _FakeTeamsService service;
  late TeamsNotifier notifier;

  setUp(() {
    service = _FakeTeamsService();
    notifier = TeamsNotifier(teams: service);
  });

  Future<void> addTeams({required bool secondIsLocked}) async {
    await notifier.create(const {'id': 'viejo'});
    await notifier.create({'id': 'nuevo', 'locked': secondIsLocked});
  }

  List<TeamModel> shownTeams() => notifier.groups.expand((group) => group.items).toList();

  test('lee del equipo si queda fuera del plan, y sin el dato no lo está', () {
    expect(TeamModel.fromJson(const {'id': 'a', 'name': 'A', 'lockedByPlan': true}).isLockedByPlan, isTrue);
    expect(TeamModel.fromJson(const {'id': 'a', 'name': 'A'}).isLockedByPlan, isFalse);
  });

  test('al borrar un equipo vuelve a leer cuáles siguen bloqueados', () async {
    await addTeams(secondIsLocked: true);

    await notifier.delete('viejo');

    expect(service.reads, 1);
    expect(shownTeams().single.isLockedByPlan, isFalse);
  });

  test('al editar uno también, porque desactivarlo libera su lugar', () async {
    await addTeams(secondIsLocked: true);

    await notifier.update('viejo', const {});

    expect(service.reads, 1);
  });

  test('sin equipos bloqueados no vuelve a leer la lista', () async {
    await addTeams(secondIsLocked: false);

    await notifier.delete('viejo');

    expect(service.reads, 0);
  });

  test('si la relectura falla, el borrado se mantiene', () async {
    await addTeams(secondIsLocked: true);
    service.failsReading = true;

    await notifier.delete('viejo');

    expect(shownTeams().map((team) => team.id), ['nuevo']);
  });
}
