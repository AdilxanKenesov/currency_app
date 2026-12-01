part of 'home_bloc.dart';

@immutable
sealed class HomeState {}

final class HomeInitial extends HomeState {}

final class HomeLoading extends HomeState {}

final class HomeSuccess extends HomeState {
  HomeSuccess(
    this.currencies, {
    this.isOffline = false,
    this.savedAt,
    this.refreshing = false,
  });

  final List<Currency> currencies;

  final bool isOffline;
  final DateTime? savedAt;
  final bool refreshing;

  DateTime? get date => currencies.isEmpty ? null : currencies.first.date;

  Currency? byCode(String code) {
    if (code == 'UZS') return Currency.uzs;
    for (final c in currencies) {
      if (c.code == code) return c;
    }
    return null;
  }

  HomeSuccess copyWith({bool? refreshing}) => HomeSuccess(
    currencies,
    isOffline: isOffline,
    savedAt: savedAt,
    refreshing: refreshing ?? this.refreshing,
  );
}

final class HomeFailure extends HomeState {
  HomeFailure(this.errorMessage);

  final String errorMessage;
}
