import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/billing/data/models/organization_subscription_model.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_expiry_rules.dart';
import 'package:sport_platform/modules/admin/billing/domain/subscription_filter.dart';

/// Una organización lista para dibujar: su suscripción y dónde está frente a su fecha de fin.
class SubscriptionRow {
  final OrganizationSubscriptionModel subscription;
  final SubscriptionExpiryView expiry;

  const SubscriptionRow({required this.subscription, required this.expiry});
}

/// [today] es `yyyy-MM-dd`: todas las filas de una carga se comparan contra el mismo día.
SubscriptionRow buildSubscriptionRow(OrganizationSubscriptionModel subscription, String today) =>
    SubscriptionRow(subscription: subscription, expiry: buildExpiryView(subscription, today));

bool _matchesFilter(SubscriptionRow row, SubscriptionFilter filter) {
  if (filter == SubscriptionFilter.all) return true;
  if (filter == SubscriptionFilter.expiringSoon) return needsFollowUp(row.expiry);
  return row.subscription.plan == filter.plan;
}

/// Todas las palabras de [query] deben aparecer en el nombre, sin importar tildes ni mayúsculas.
bool _matchesQuery(SubscriptionRow row, String query) {
  final name = foldForComparison(row.subscription.organizationName);
  return foldForComparison(query).split(RegExp(r'\s+')).where((word) => word.isNotEmpty).every(name.contains);
}

/// Las filas que dejan la búsqueda y el filtro; siempre una lista nueva.
List<SubscriptionRow> filterSubscriptionRows(List<SubscriptionRow> rows, {required String query, required SubscriptionFilter filter}) =>
    rows.where((row) => _matchesFilter(row, filter) && _matchesQuery(row, query)).toList();

/// Por nombre, salvo en la lista de seguimiento, donde va primero el que termina antes (uno ya vencido, con días negativos, es
/// el más urgente). Devuelve una lista nueva.
List<SubscriptionRow> sortSubscriptionRows(List<SubscriptionRow> rows, SubscriptionFilter filter) {
  int byName(SubscriptionRow a, SubscriptionRow b) =>
      foldForComparison(a.subscription.organizationName).compareTo(foldForComparison(b.subscription.organizationName));
  final sorted = [...rows];
  if (filter != SubscriptionFilter.expiringSoon) return sorted..sort(byName);
  return sorted..sort((a, b) {
    final byDaysLeft = (a.expiry.daysLeft ?? 0).compareTo(b.expiry.daysLeft ?? 0);
    return byDaysLeft != 0 ? byDaysLeft : byName(a, b);
  });
}

/// Cuántas organizaciones mostraría cada filtro: el número de cada ficha.
Map<SubscriptionFilter, int> countByFilter(List<SubscriptionRow> rows) => {
  for (final filter in SubscriptionFilter.values) filter: rows.where((row) => _matchesFilter(row, filter)).length,
};
