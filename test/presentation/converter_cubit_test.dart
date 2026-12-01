import 'package:currency_app/presentation/screens/converter/converter_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ConverterCubit cubit;

  setUp(() => cubit = ConverterCubit());
  tearDown(() => cubit.close());

  test('convert goes through UZS rates', () {
    expect(ConverterCubit.convert(1250, 11990.54, 1), closeTo(14988175, 1e-6));
    expect(
      ConverterCubit.convert(100, 13136.84, 146.24),
      closeTo(8983.07, 0.01),
    );
    expect(ConverterCubit.convert(5, 1, 0), 0);
  });

  test('keypad input', () {
    cubit.clear();
    for (final k in ['1', '2', ',', '5', '0', '7']) {
      cubit.press(k);
    }
    expect(cubit.state.input, '12,50');
    expect(cubit.state.amount, 12.5);

    cubit.press(',');
    expect(cubit.state.input, '12,50');

    cubit.press('⌫');
    cubit.press('⌫');
    cubit.press('⌫');
    expect(cubit.state.input, '12');

    cubit.press('⌫');
    cubit.press('⌫');
    expect(cubit.state.input, '0');
  });

  test('leading zero is replaced and integer digits are capped', () {
    cubit.clear();
    cubit.press('7');
    expect(cubit.state.input, '7');
    for (var i = 0; i < 20; i++) {
      cubit.press('9');
    }
    expect(cubit.state.input.length, ConverterCubit.maxIntegerDigits);
  });

  test('picking the opposite currency swaps sides', () {
    expect(cubit.state.from, 'USD');
    expect(cubit.state.to, 'UZS');
    cubit.setFrom('UZS');
    expect(cubit.state.from, 'UZS');
    expect(cubit.state.to, 'USD');
    cubit.swap();
    expect(cubit.state.from, 'USD');
  });

  test('quick amounts', () {
    cubit.setAmount(5000);
    expect(cubit.state.input, '5000');
  });
}
