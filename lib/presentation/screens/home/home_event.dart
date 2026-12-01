part of 'home_bloc.dart';

@immutable
sealed class HomeEvent {}

final class LoadCurrenciesEvent extends HomeEvent {}

final class RefreshCurrenciesEvent extends HomeEvent {
  RefreshCurrenciesEvent([this.completer]);

  final Completer<void>? completer;
}
