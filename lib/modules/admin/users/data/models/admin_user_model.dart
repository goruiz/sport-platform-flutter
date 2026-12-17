import 'package:sport_platform/core/network/json_reader.dart';

/// Un rol tal como lo muestra una fila de la lista: lo justo para nombrarlo.
class UserRoleSummary {
  final String id;
  final String name;

  const UserRoleSummary({required this.id, required this.name});

  static UserRoleSummary? tryParse(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'rol de la cuenta');
    return UserRoleSummary(id: reader.requiredString('id'), name: reader.textOrEmpty('name'));
  }
}

/// Una cuenta de la lista de usuarios (propietarios, administradores o usuarios de la app).
class AdminUserModel {
  final String id;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? secondLastName;
  final String? username;
  final String email;

  /// La organización a la que pertenece; null en las cuentas de la plataforma (el propietario, los registros de la app).
  final String? organizationId;

  /// Cuándo un administrador la suspendió (no puede iniciar sesión); null mientras está activa.
  final DateTime? suspendedAt;
  final List<UserRoleSummary> roles;

  /// El plan de la organización cubre menos administradores de los que tiene: esta cuenta solo puede consultar hasta que se
  /// reactive el plan o se borren los sobrantes (siempre se conservan los creados primero). Solo lo dice el backend en administradores.
  final bool isLockedByPlan;

  const AdminUserModel({
    required this.id,
    this.firstName,
    this.middleName,
    this.lastName,
    this.secondLastName,
    this.username,
    required this.email,
    this.organizationId,
    this.suspendedAt,
    this.roles = const [],
    this.isLockedByPlan = false,
  });

  /// Los nombres y el usuario pueden faltar: una cuenta creada solo con el correo (registro desde la app) no los tiene.
  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'usuario');
    return AdminUserModel(
      id: reader.requiredString('id'),
      firstName: reader.optionalString('firstName'),
      middleName: reader.optionalString('middleName'),
      lastName: reader.optionalString('lastName'),
      secondLastName: reader.optionalString('secondLastName'),
      username: reader.optionalString('username'),
      email: reader.requiredString('email'),
      organizationId: reader.optionalString('organizationId'),
      suspendedAt: reader.optionalDateTime('suspendedAt'),
      roles: reader.list('roles', UserRoleSummary.tryParse),
      isLockedByPlan: reader.flag('lockedByPlan'),
    );
  }

  bool get isSuspended => suspendedAt != null;

  /// La misma cuenta con su nueva suspensión: la respuesta del backend al suspender no trae los roles, así que solo se
  /// toma de ella la fecha y la fila cambia sin volver a leer la página.
  AdminUserModel withSuspendedAt(DateTime? newSuspendedAt) => AdminUserModel(
        id: id,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
        secondLastName: secondLastName,
        username: username,
        email: email,
        organizationId: organizationId,
        suspendedAt: newSuspendedAt,
        roles: roles,
        isLockedByPlan: isLockedByPlan,
      );
}
