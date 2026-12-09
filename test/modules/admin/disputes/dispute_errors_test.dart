import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/disputes/domain/dispute_errors.dart';

void main() {
  test('score input accepts only whole non-negative values', () {
    expect(parseNonNegativeInteger(' 0 '), 0);
    expect(parseNonNegativeInteger('9'), 9);
    expect(parseNonNegativeInteger('-1'), isNull);
    expect(parseNonNegativeInteger('1.5'), isNull);
    expect(parseNonNegativeInteger(''), isNull);
  });

  test('score pairs must be both present or both omitted', () {
    expect(hasCompletePair('', ' '), isTrue);
    expect(hasCompletePair('1', '0'), isTrue);
    expect(hasCompletePair('1', ''), isFalse);
  });
}
