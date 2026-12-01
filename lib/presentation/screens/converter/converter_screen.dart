import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/theme/app_theme.dart';
import 'package:currency_app/core/utils/formatters.dart';
import 'package:currency_app/domain/model/currency.dart';
import 'package:currency_app/presentation/screens/home/home_bloc.dart';
import 'package:currency_app/presentation/widgets/change_label.dart';
import 'package:currency_app/presentation/widgets/currency_picker_sheet.dart';
import 'package:currency_app/presentation/widgets/flag_avatar.dart';
import 'package:currency_app/presentation/widgets/glass.dart';
import 'package:currency_app/presentation/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'converter_cubit.dart';

class ConverterScreen extends StatelessWidget {
  const ConverterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeBloc>().state;
    final s = context.watch<ConverterCubit>().state;
    final bottom = MediaQuery.paddingOf(context).bottom + 104;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 10, 20, bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Markaziy bank kursi bo‘yicha', style: AppText.caption),
            const SizedBox(height: 2),
            Text('Konvertor', style: AppText.h1),
            const SizedBox(height: 18),
            if (home is HomeFailure)
              Expanded(
                child: Center(
                  child: ErrorView(
                    message: home.errorMessage,
                    onRetry: () =>
                        context.read<HomeBloc>().add(LoadCurrenciesEvent()),
                  ),
                ),
              )
            else if (home is! HomeSuccess)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else
              Expanded(
                child: _Body(home: home, state: s),
              ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.home, required this.state});
  final HomeSuccess home;
  final ConverterState state;

  Future<void> _pick(BuildContext context, {required bool from}) async {
    final cubit = context.read<ConverterCubit>();
    final code = await showCurrencyPicker(
      context,
      currencies: home.currencies,
      selected: from ? state.from : state.to,
    );
    if (code == null) return;
    from ? cubit.setFrom(code) : cubit.setTo(code);
  }

  @override
  Widget build(BuildContext context) {
    final from = home.byCode(state.from) ?? Currency.uzs;
    final to = home.byCode(state.to) ?? Currency.uzs;
    final result = ConverterCubit.convert(state.amount, from.rate, to.rate);
    final unit = ConverterCubit.convert(1, from.rate, to.rate);
    final changeOf = from.code != 'UZS' ? from : to;
    final cubit = context.read<ConverterCubit>();

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Column(
              children: [
                _AmountBox(
                  currency: from,
                  amount: _formatInput(state.input),
                  active: true,
                  onPick: () => _pick(context, from: true),
                ),
                const SizedBox(height: 10),
                _AmountBox(
                  currency: to,
                  amount: Fmt.number(result, decimals: 2),
                  onPick: () => _pick(context, from: false),
                ),
              ],
            ),
            _SwapButton(
              onTap: () {
                HapticFeedback.lightImpact();
                cubit.swap();
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                '1 ${from.code} = ${Fmt.number(unit)} ${to.code}',
                style: const TextStyle(color: AppColors.muted, fontSize: 13.5),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (changeOf.code != 'UZS') ...[
              const Text('  ·  ', style: TextStyle(color: AppColors.muted)),
              ChangeLabel(percent: changeOf.diffPercent),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (i, v) in const [100, 500, 1000, 5000].indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Glass(
                  radius: 14,
                  onTap: () => cubit.setAmount(v),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    Fmt.number(v.toDouble(), decimals: 0),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        const Expanded(child: _Keypad()),
      ],
    );
  }

  static String _formatInput(String input) {
    final parts = input.split(',');
    final intPart = Fmt.number(double.tryParse(parts[0]) ?? 0, decimals: 0);
    return parts.length > 1 ? '$intPart,${parts[1]}' : intPart;
  }
}

class _AmountBox extends StatelessWidget {
  const _AmountBox({
    required this.currency,
    required this.amount,
    required this.onPick,
    this.active = false,
  });

  final Currency currency;
  final String amount;
  final VoidCallback onPick;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Material(
                color: AppColors.pill,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onPick,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
                    child: Row(
                      children: [
                        FlagAvatar(code: currency.code, size: 32),
                        const SizedBox(width: 10),
                        Text(
                          currency.code,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.muted,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    children: [
                      Text(
                        amount,
                        style: AppText.big(size: active ? 30 : 26)
                            .copyWith(letterSpacing: -1),
                      ),
                      if (active) const _Caret(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(currency.nameUz, style: AppText.caption),
        ],
      ),
    );
  }
}

class _Caret extends StatefulWidget {
  const _Caret();

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Container(
        width: 2,
        height: 30,
        margin: const EdgeInsets.only(left: 3),
        color: AppColors.text,
      ),
    );
  }
}

class _SwapButton extends StatelessWidget {
  const _SwapButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Valyutalarni almashtirish',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF171717), width: 5),
          ),
          child: const Icon(
            Icons.swap_vert_rounded,
            color: AppColors.onAccent,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad();

  static const keys = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    ',',
    '0',
    '⌫',
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ConverterCubit>();
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 8.0;
        final h = ((box.maxHeight - gap * 3) / 4).clamp(40.0, 72.0);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var row = 0; row < 4; row++)
              Padding(
                padding: EdgeInsets.only(top: row == 0 ? 0 : gap),
                child: Row(
                  children: [
                    for (var col = 0; col < 3; col++) ...[
                      if (col > 0) const SizedBox(width: gap),
                      Expanded(
                        child: _Key(
                          label: keys[row * 3 + col],
                          height: h,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            cubit.press(keys[row * 3 + col]);
                          },
                          onLongPress: keys[row * 3 + col] == '⌫'
                              ? cubit.clear
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    required this.height,
    required this.onTap,
    this.onLongPress,
  });
  final String label;
  final double height;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.key,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          height: height,
          child: Center(
            child: label == '⌫'
                ? const Icon(
                    Icons.backspace_outlined,
                    size: 22,
                    color: AppColors.text,
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
