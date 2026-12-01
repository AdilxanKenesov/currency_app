import 'package:currency_app/domain/model/currency.dart';
import 'package:currency_app/domain/repository/currency_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ArchiveState {
  const ArchiveState({
    required this.date,
    this.currencies = const [],
    this.loading = true,
    this.failed = false,
  });

  final DateTime date;

  final List<Currency> currencies;

  final bool loading;

  final bool failed;

  DateTime? get effectiveDate =>
      currencies.isEmpty ? null : currencies.first.date;
}

class ArchiveCubit extends Cubit<ArchiveState> {
  ArchiveCubit(this._repository)
    : super(ArchiveState(date: _today().subtract(const Duration(days: 1)))) {
    load(state.date);
  }

  final CurrencyRepository _repository;

  int _request = 0;

  static final firstDate = DateTime(2000, 1, 1);

  Future<void> load(DateTime date) async {
    final day = DateTime(date.year, date.month, date.day);
    if (day.isAfter(_today())) return;

    final id = ++_request;
    emit(ArchiveState(date: day, currencies: state.currencies, loading: true));
    try {
      final list = await _repository.getByDate(day);
      if (isClosed || id != _request) return;
      emit(ArchiveState(date: day, currencies: list, loading: false));
    } catch (_) {
      if (isClosed || id != _request) return;
      emit(ArchiveState(date: day, loading: false, failed: true));
    }
  }

  void shiftWeek(int weeks) {
    var next = state.date.add(Duration(days: 7 * weeks));
    if (next.isAfter(_today())) next = _today();
    load(next);
  }

  void retry() => load(state.date);

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }
}
