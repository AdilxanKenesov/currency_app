import 'package:flutter_bloc/flutter_bloc.dart';

class ConverterState {
  const ConverterState({this.from = 'USD', this.to = 'UZS', this.input = '1'});

  final String from;
  final String to;

  final String input;

  double get amount => double.tryParse(input.replaceAll(',', '.')) ?? 0;

  ConverterState copyWith({String? from, String? to, String? input}) =>
      ConverterState(
        from: from ?? this.from,
        to: to ?? this.to,
        input: input ?? this.input,
      );
}

class ConverterCubit extends Cubit<ConverterState> {
  ConverterCubit() : super(const ConverterState());

  static const maxIntegerDigits = 12;
  static const maxDecimals = 2;

  static double convert(double amount, double fromRate, double toRate) =>
      toRate == 0 ? 0 : amount * fromRate / toRate;

  void setFrom(String code) {
    if (code == state.to) {
      emit(state.copyWith(from: code, to: state.from));
    } else {
      emit(state.copyWith(from: code));
    }
  }

  void setTo(String code) {
    if (code == state.from) {
      emit(state.copyWith(to: code, from: state.to));
    } else {
      emit(state.copyWith(to: code));
    }
  }

  void swap() => emit(state.copyWith(from: state.to, to: state.from));

  void setAmount(num value) {
    final s = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
    emit(state.copyWith(input: s.replaceAll('.', ',')));
  }

  void press(String key) {
    final input = state.input;
    if (key == '⌫') {
      emit(
        state.copyWith(
          input: input.length <= 1 ? '0' : input.substring(0, input.length - 1),
        ),
      );
      return;
    }
    if (key == ',') {
      if (!input.contains(',')) emit(state.copyWith(input: '$input,'));
      return;
    }
    final parts = input.split(',');
    if (parts.length == 2 && parts[1].length >= maxDecimals) return;
    final integerDigits = parts[0].replaceFirst(RegExp('^0+'), '').length;
    if (parts.length == 1 && integerDigits >= maxIntegerDigits) return;
    emit(state.copyWith(input: input == '0' ? key : '$input$key'));
  }

  void clear() => emit(state.copyWith(input: '0'));
}
