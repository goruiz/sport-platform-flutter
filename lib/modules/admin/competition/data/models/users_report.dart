import 'package:sport_platform/core/network/json_reader.dart';

/// Las cuentas creadas en un mes (`month` es `yyyy-MM`).
class AccountsByMonth {
  final String month;
  final int accounts;

  const AccountsByMonth({required this.month, required this.accounts});

  /// El año y el mes ya separados; null si el backend manda un mes que no tiene la forma `yyyy-MM`.
  DateTime? get firstDay {
    final parts = month.split('-');
    final year = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final monthNumber = parts.length == 2 ? int.tryParse(parts[1]) : null;
    return year == null || monthNumber == null ? null : DateTime(year, monthNumber);
  }
}

/// Las cuentas de una organización; la línea sin organización es la del propietario de la plataforma.
class AccountsByOrganization {
  final String? organizationId;

  /// Null en la línea del propietario y en una organización que ya no existe.
  final String? organizationName;
  final int accounts;

  const AccountsByOrganization({required this.organizationId, required this.organizationName, required this.accounts});
}

/// Las cuentas y los jugadores que quien mira puede ver, sumados (`GET /users/report`). Las cuentas suspendidas **siguen
/// dentro de cada total** y además se cuentan aparte: «120 (5 suspendidas)» y no «115».
class UsersReport {
  final int owners;
  final int admins;
  final int appUsers;
  final int suspendedOwners;
  final int suspendedAdmins;
  final int suspendedAppUsers;
  final int suspendedAccounts;
  final int verifiedEmails;
  final int unverifiedEmails;

  /// Los últimos meses en orden, el actual al final; un mes sin cuentas nuevas viene con cero.
  final List<AccountsByMonth> accountsByMonth;

  /// Solo para el propietario; vacío para un administrador.
  final List<AccountsByOrganization> accountsByOrganization;
  final int playersWithTeam;

  /// Los jugadores sin ningún equipo; solo lo recibe el propietario (null para un administrador).
  final int? playersWithoutTeam;

  const UsersReport({
    required this.owners,
    required this.admins,
    required this.appUsers,
    required this.suspendedOwners,
    required this.suspendedAdmins,
    required this.suspendedAppUsers,
    required this.suspendedAccounts,
    required this.verifiedEmails,
    required this.unverifiedEmails,
    required this.accountsByMonth,
    required this.accountsByOrganization,
    required this.playersWithTeam,
    required this.playersWithoutTeam,
  });

  factory UsersReport.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'reporte de usuarios');
    int count(String field) => reader.optionalInt(field) ?? 0;
    return UsersReport(
      owners: count('owners'),
      admins: count('admins'),
      appUsers: count('appUsers'),
      suspendedOwners: count('suspendedOwners'),
      suspendedAdmins: count('suspendedAdmins'),
      suspendedAppUsers: count('suspendedAppUsers'),
      suspendedAccounts: count('suspendedAccounts'),
      verifiedEmails: count('verifiedEmails'),
      unverifiedEmails: count('unverifiedEmails'),
      accountsByMonth: reader.list('accountsByMonth', _monthFromJson),
      accountsByOrganization: reader.list('accountsByOrganization', _organizationFromJson),
      playersWithTeam: count('playersWithTeam'),
      playersWithoutTeam: reader.optionalInt('playersWithoutTeam'),
    );
  }

  static AccountsByMonth _monthFromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'cuentas por mes');
    return AccountsByMonth(month: reader.requiredString('month'), accounts: reader.optionalInt('accounts') ?? 0);
  }

  static AccountsByOrganization _organizationFromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'cuentas por organización');
    return AccountsByOrganization(
      organizationId: reader.optionalString('organizationId'),
      organizationName: reader.optionalString('organizationName'),
      accounts: reader.optionalInt('accounts') ?? 0,
    );
  }
}
