import 'package:currency_app/core/utils/formatters.dart';
import 'package:currency_app/data/source/local/currency_cache.dart';
import 'package:currency_app/data/source/remote/api/currency_api.dart';
import 'package:currency_app/domain/model/chart_range.dart';
import 'package:currency_app/domain/model/currency.dart';
import 'package:currency_app/domain/model/rate_point.dart';
import 'package:currency_app/domain/model/today_rates.dart';
import 'package:currency_app/domain/repository/currency_repository.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  CurrencyRepositoryImpl(this._api, this._cache);

  final CurrencyApi _api;
  final CurrencyCache _cache;

  final Map<String, List<Currency>> _byDate = {};
  final Map<String, RatePoint?> _points = {};

  static const _batchSize = 6;

  @override
  Future<TodayRates> getToday() async {
    try {
      final list = await _api.getCurrencies();
      await _cache.saveToday(list);
      return TodayRates(
        list.map((e) => e.toModel()).toList(),
        isOffline: false,
      );
    } catch (_) {
      final cached = _cache.readToday();
      if (cached == null || cached.isEmpty) rethrow;
      return TodayRates(
        cached.map((e) => e.toModel()).toList(),
        isOffline: true,
        savedAt: _cache.savedAt,
      );
    }
  }

  @override
  Future<List<Currency>> getByDate(DateTime date) async {
    final key = Fmt.apiDate(date);
    final hit = _byDate[key];
    if (hit != null) return hit;
    final list = (await _api.getCurrenciesByDate(date))
        .map((e) => e.toModel())
        .toList();
    _byDate[key] = list;
    return list;
  }

  @override
  Future<List<RatePoint>> getHistory(
    String code,
    ChartRange range, {
    DateTime? until,
  }) async {
    final end = _dateOnly(until ?? DateTime.now());
    final days = <DateTime>[
      for (var i = range.days; i >= 0; i -= range.step)
        end.subtract(Duration(days: i)),
    ];
    if (days.last != end) days.add(end);

    final results = <RatePoint?>[];
    for (var i = 0; i < days.length; i += _batchSize) {
      final chunk = days.sublist(i, (i + _batchSize).clamp(0, days.length));
      results.addAll(await Future.wait(chunk.map((d) => _point(code, d))));
    }

    final seen = <DateTime>{};
    final points = <RatePoint>[
      for (final p in results)
        if (p != null && seen.add(p.date)) p,
    ]..sort((a, b) => a.date.compareTo(b.date));
    return points;
  }

  Future<RatePoint?> _point(String code, DateTime day) async {
    final key = '$code/${Fmt.apiDate(day)}';
    if (_points.containsKey(key)) return _points[key];
    try {
      final response = await _api.getCurrency(code, day);
      final model = response?.toModel();
      final point = model == null ? null : RatePoint(model.date, model.rate);
      _points[key] = point;
      return point;
    } catch (_) {
      return null;
    }
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
