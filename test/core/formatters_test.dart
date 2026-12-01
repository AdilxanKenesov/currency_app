import 'package:currency_app/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const nb = ' ';

  test('number groups thousands and uses decimal comma', () {
    expect(Fmt.number(11990.54), '11${nb}990,54');
    expect(Fmt.number(14988175), '14${nb}988${nb}175,00');
    expect(Fmt.number(146.24), '146,24');
  });

  test('small rates get four decimals', () {
    expect(Fmt.number(1.2345), '1,2345');
  });

  test('signed and percent', () {
    expect(Fmt.signed(-12.39), '-12,39');
    expect(Fmt.signed(4), '+4,00');
    expect(Fmt.percent(-0.1033), '0.10%');
  });

  test('dates', () {
    final d = DateTime(2026, 11, 5);
    expect(Fmt.longDate(d), '5-noyabr, 2026');
    expect(Fmt.dotDate(d), '05.11.2026');
    expect(Fmt.apiDate(d), '2026-11-05');
    expect(Fmt.parseDotDate('25.11.2026'), DateTime(2026, 11, 25));
    expect(Fmt.parseDotDate('bad'), isNull);
  });
}
