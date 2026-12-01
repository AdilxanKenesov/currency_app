import 'package:currency_app/core/utils/formatters.dart';
import 'package:currency_app/data/source/remote/response/currency_response.dart';
import 'package:dio/dio.dart';

class CurrencyApi {
  CurrencyApi([Dio? dio])
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://cbu.uz',
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 20),
              sendTimeout: const Duration(seconds: 20),
            ),
          );

  final Dio _dio;

  static const _path = '/uz/arkhiv-kursov-valyut/json';

  Future<List<CurrencyResponse>> getCurrencies() => _getList('$_path/');

  Future<List<CurrencyResponse>> getCurrenciesByDate(DateTime date) =>
      _getList('$_path/all/${Fmt.apiDate(date)}/');

  Future<CurrencyResponse?> getCurrency(String code, DateTime date) async {
    final list = await _getList('$_path/$code/${Fmt.apiDate(date)}/');
    return list.isEmpty ? null : list.first;
  }

  Future<List<CurrencyResponse>> _getList(String path) async {
    final result = await _dio.get<List<dynamic>>(path);
    return (result.data ?? const [])
        .map((e) => CurrencyResponse.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
