import 'package:intl/intl.dart';

const int _centsPerUnit = 100;

/// Un monto en centavos escrito como dinero en el idioma [locale] («US$15,00»): el backend cobra y guarda centavos enteros.
String formatMoney(int amountCents, String currency, String locale) =>
    NumberFormat.currency(locale: locale, name: currency).format(amountCents / _centsPerUnit);

/// Un monto escrito en unidades («15.5») como los centavos enteros que guarda el backend; redondear evita el 15.499999 del double.
int toCents(double amount) => (amount * _centsPerUnit).round();

double fromCents(int amountCents) => amountCents / _centsPerUnit;

/// Lee un número escrito en un campo (con punto o con coma decimal); null si no es un número.
double? parseAmount(String text) => double.tryParse(text.trim().replaceAll(',', '.'));
