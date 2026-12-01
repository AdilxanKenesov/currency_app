import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:currency_app/domain/model/currency.dart';
import 'package:currency_app/domain/repository/currency_repository.dart';
import 'package:currency_app/presentation/widgets/state_views.dart';
import 'package:meta/meta.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repository) : super(HomeInitial()) {
    on<LoadCurrenciesEvent>(_onLoad);
    on<RefreshCurrenciesEvent>(_onRefresh);
  }

  final CurrencyRepository _repository;

  Future<void> _onLoad(
    LoadCurrenciesEvent event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());
    await _fetch(emit);
  }

  Future<void> _onRefresh(
    RefreshCurrenciesEvent event,
    Emitter<HomeState> emit,
  ) async {
    final current = state;
    if (current is HomeSuccess) emit(current.copyWith(refreshing: true));
    await _fetch(emit, keepOnError: current is HomeSuccess ? current : null);
    event.completer?.complete();
  }

  Future<void> _fetch(
    Emitter<HomeState> emit, {
    HomeSuccess? keepOnError,
  }) async {
    try {
      final today = await _repository.getToday();
      emit(
        HomeSuccess(
          today.currencies,
          isOffline: today.isOffline,
          savedAt: today.savedAt,
        ),
      );
    } catch (e) {
      emit(
        keepOnError?.copyWith(refreshing: false) ??
            HomeFailure(friendlyError(e)),
      );
    }
  }
}
