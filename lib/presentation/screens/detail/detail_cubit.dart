import 'package:currency_app/domain/model/chart_range.dart';
import 'package:currency_app/domain/model/rate_point.dart';
import 'package:currency_app/domain/repository/currency_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DetailState {
  const DetailState({
    this.range = ChartRange.month,
    this.points = const [],
    this.loading = true,
    this.failed = false,
  });

  final ChartRange range;
  final List<RatePoint> points;
  final bool loading;
  final bool failed;

  double? get min => points.isEmpty
      ? null
      : points.map((p) => p.rate).reduce((a, b) => a < b ? a : b);
  double? get max => points.isEmpty
      ? null
      : points.map((p) => p.rate).reduce((a, b) => a > b ? a : b);
  double? get average => points.isEmpty
      ? null
      : points.map((p) => p.rate).reduce((a, b) => a + b) / points.length;
}

class DetailCubit extends Cubit<DetailState> {
  DetailCubit(this._repository, this.code) : super(const DetailState()) {
    select(ChartRange.month);
  }

  final CurrencyRepository _repository;
  final String code;
  int _request = 0;

  Future<void> select(ChartRange range) async {
    final id = ++_request;
    emit(DetailState(range: range, points: state.points, loading: true));
    final points = await _repository.getHistory(code, range);
    if (isClosed || id != _request) return;
    emit(
      DetailState(
        range: range,
        points: points,
        loading: false,
        failed: points.length < 2,
      ),
    );
  }

  void retry() => select(state.range);
}
