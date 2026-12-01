import 'currency.dart';

class TodayRates {
  const TodayRates(this.currencies, {required this.isOffline, this.savedAt});

  final List<Currency> currencies;
  final bool isOffline;
  final DateTime? savedAt;
}
