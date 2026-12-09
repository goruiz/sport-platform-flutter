import 'package:sport_platform/core/network/json_reader.dart';

/// Un día sin partidos (feriado o descanso). El calendario los omite; aquí solo se cuentan para avisar si hay o no.
class ScheduleHolidayModel {
  final String id;
  final String name;

  const ScheduleHolidayModel({required this.id, required this.name});

  factory ScheduleHolidayModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'feriado');
    return ScheduleHolidayModel(id: reader.requiredString('id'), name: reader.textOrEmpty('name'));
  }
}
