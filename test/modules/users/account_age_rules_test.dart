import 'package:flutter_test/flutter_test.dart';
import 'package:de_rebote/core/utils/account_age_rules.dart';
import 'package:de_rebote/core/utils/birth_date_rules.dart';

void main() {
  final today = DateTime(2026, 11, 10);

  test('los años cumplidos cambian el día del cumpleaños', () {
    expect(ageOn(DateTime(2013, 11, 10), today: today), 13);
    expect(ageOn(DateTime(2013, 11, 11), today: today), 12);
  });

  test('por debajo de 13 no hay cuenta, ni con autorización', () {
    final twelve = DateTime(2013, 11, 11);
    expect(checkBirthDate(twelve, today: today), BirthDateIssue.belowMinimumAge);
    expect(needsGuardianConsent(twelve, today: today), isFalse);
  });

  test('con 13 y 14 años hace falta la autorización; desde los 15 no', () {
    expect(needsGuardianConsent(DateTime(2013, 11, 10), today: today), isTrue);
    expect(needsGuardianConsent(DateTime(2011, 11, 11), today: today), isTrue);
    expect(needsGuardianConsent(DateTime(2011, 11, 10), today: today), isFalse);
  });
}
