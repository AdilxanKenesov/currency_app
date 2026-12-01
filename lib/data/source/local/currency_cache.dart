import 'dart:convert';

import 'package:currency_app/data/source/remote/response/currency_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyCache {
  CurrencyCache(this._prefs);

  final SharedPreferences _prefs;

  static const _ratesKey = 'cache.today.rates';
  static const _savedAtKey = 'cache.today.savedAt';

  Future<void> saveToday(List<CurrencyResponse> list) async {
    await _prefs.setString(
      _ratesKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
    await _prefs.setInt(_savedAtKey, DateTime.now().millisecondsSinceEpoch);
  }

  List<CurrencyResponse>? readToday() {
    final raw = _prefs.getString(_ratesKey);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as List)
          .map((e) => CurrencyResponse.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  DateTime? get savedAt {
    final ms = _prefs.getInt(_savedAtKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }
}
