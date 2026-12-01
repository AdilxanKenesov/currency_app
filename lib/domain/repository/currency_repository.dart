import 'package:currency_app/domain/model/chart_range.dart';
import 'package:currency_app/domain/model/currency.dart';
import 'package:currency_app/domain/model/rate_point.dart';
import 'package:currency_app/domain/model/today_rates.dart';

abstract interface class CurrencyRepository {
  Future<TodayRates> getToday();

  Future<List<Currency>> getByDate(DateTime date);

  Future<List<RatePoint>> getHistory(
    String code,
    ChartRange range, {
    DateTime? until,
  });
}
