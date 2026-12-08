import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/email_rules.dart';

void main() {
  group('emailIssueOf', () {
    test('un correo vacío o ausente se pide', () {
      expect(emailIssueOf(null), EmailIssue.empty);
      expect(emailIssueOf(''), EmailIssue.empty);
    });

    test('lo que no trae arroba no parece un correo', () {
      expect(emailIssueOf('ana.email.com'), EmailIssue.invalid);
    });

    test('un correo con arroba sirve: el backend es quien lo valida de verdad', () {
      expect(emailIssueOf('ana@email.com'), isNull);
    });

    test('no recorta espacios: de eso se ocupa quien los acepta', () {
      expect(emailIssueOf(' '), EmailIssue.invalid);
    });
  });

  test('cada problema se explica con su texto de inicio de sesión', () {
    expect(EmailIssue.empty.translationKey, LocaleKeys.login_email_required);
    expect(EmailIssue.invalid.translationKey, LocaleKeys.login_email_invalid);
  });
}
