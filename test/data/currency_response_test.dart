import 'package:currency_app/data/source/remote/response/currency_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps API response and normalises nominal to one unit', () {
    final model = CurrencyResponse.fromJson({
      'Ccy': 'IDR',
      'CcyNm_UZ': 'Indoneziya rupiyasi',
      'CcyNm_EN': 'Indonesian Rupiah',
      'Nominal': '10',
      'Rate': '7.25',
      'Diff': '-0.05',
      'Date': '25.11.2026',
    }).toModel();

    expect(model.code, 'IDR');
    expect(model.nominal, 10);
    expect(model.rate, closeTo(0.725, 1e-9));
    expect(model.diff, closeTo(-0.005, 1e-9));
    expect(model.date, DateTime(2026, 11, 25));
  });

  test('diffPercent is relative to the previous rate', () {
    final model = CurrencyResponse.fromJson({
      'Ccy': 'USD',
      'Nominal': '1',
      'Rate': '11990.54',
      'Diff': '-12.39',
      'Date': '25.11.2026',
    }).toModel();

    expect(model.diffPercent, closeTo(-12.39 / 12002.93 * 100, 1e-9));
    expect(model.isUp, isFalse);
  });
}
