import 'package:sport_platform/modules/admin/competition/data/models/users_report.dart';

/// Lo que dibuja una barra del gráfico de cuentas por mes, ya en proporción.
class MonthBar {
  final AccountsByMonth month;

  /// De 0 a 1 respecto al mes con más cuentas; un mes con cuentas nunca queda en cero para que se vea.
  final double fraction;

  const MonthBar({required this.month, required this.fraction});
}

/// Las barras del gráfico, todas en la misma escala (la del mes con más cuentas).
List<MonthBar> buildMonthBars(List<AccountsByMonth> months) {
  final highest = months.fold<int>(0, (top, month) => month.accounts > top ? month.accounts : top);
  return [
    for (final month in months)
      MonthBar(month: month, fraction: highest == 0 ? 0 : (month.accounts / highest).clamp(month.accounts > 0 ? 0.04 : 0, 1).toDouble()),
  ];
}

/// El total de cuentas nuevas en los meses del gráfico.
int sumMonthlyAccounts(List<AccountsByMonth> months) => months.fold(0, (sum, month) => sum + month.accounts);

/// Las organizaciones de la que tiene más cuentas a la que tiene menos; la del propietario (sin organización) al final de sus empates.
List<AccountsByOrganization> sortOrganizationsByAccounts(List<AccountsByOrganization> lines) {
  final sorted = [...lines];
  sorted.sort((a, b) {
    final byAccounts = b.accounts.compareTo(a.accounts);
    if (byAccounts != 0) return byAccounts;
    return (a.organizationName ?? '~').toLowerCase().compareTo((b.organizationName ?? '~').toLowerCase());
  });
  return sorted;
}

