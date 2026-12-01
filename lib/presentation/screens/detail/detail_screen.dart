import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/theme/app_theme.dart';
import 'package:currency_app/core/utils/formatters.dart';
import 'package:currency_app/domain/model/chart_range.dart';
import 'package:currency_app/domain/model/currency.dart';
import 'package:currency_app/domain/repository/currency_repository.dart';
import 'package:currency_app/presentation/screens/converter/converter_cubit.dart';
import 'package:currency_app/presentation/screens/shell/nav_cubit.dart';
import 'package:currency_app/presentation/widgets/change_label.dart';
import 'package:currency_app/presentation/widgets/flag_avatar.dart';
import 'package:currency_app/presentation/widgets/glass.dart';
import 'package:currency_app/presentation/widgets/globe/globe_backdrop.dart';
import 'package:currency_app/presentation/widgets/rate_chart.dart';
import 'package:currency_app/presentation/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'detail_cubit.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.currency});

  final Currency currency;

  static Route<void> route(Currency currency) => PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, _, _) => BlocProvider(
      create: (_) =>
          DetailCubit(context.read<CurrencyRepository>(), currency.code),
      child: DetailScreen(currency: currency),
    ),
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, .04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );

  void _convert(BuildContext context) {
    context.read<ConverterCubit>().setFrom(currency.code);
    context.read<NavCubit>().go(AppTab.converter);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = currency;
    return Scaffold(
      body: GlobeBackdrop(
        placement: GlobePlacement.detail,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            physics: const BouncingScrollPhysics(),
            children: [
              Row(
                children: [
                  GlassIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Orqaga',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      '${c.code} / UZS',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  FlagAvatar(code: c.code, size: 64),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.nameUz, style: AppText.caption),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: Fmt.number(c.rate),
                                  style: AppText.big(),
                                ),
                                TextSpan(
                                  text: ' so‘m',
                                  style: AppText.big(size: 16).copyWith(
                                    letterSpacing: 0,
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            ChangeLabel(percent: c.diffPercent, fontSize: 13),
                            const SizedBox(width: 8),
                            Text(
                              '${Fmt.signed(c.diff)} so‘m',
                              style: AppText.caption.copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const _RangeTabs(),
              const SizedBox(height: 18),
              const _ChartCard(),
              const SizedBox(height: 12),
              const _Stats(),
              const SizedBox(height: 6),
              _KeyValue('Nominal', '${c.nominal} ${c.code}'),
              _KeyValue('Oxirgi yangilanish', Fmt.dotDate(c.date)),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => _convert(context),
                icon: const Icon(Icons.swap_horiz_rounded),
                label: const Text('Konvertatsiya qilish'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.onAccent,
                  minimumSize: const Size.fromHeight(58),
                  textStyle: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RangeTabs extends StatelessWidget {
  const _RangeTabs();

  @override
  Widget build(BuildContext context) {
    final range = context.select((DetailCubit c) => c.state.range);
    return Glass(
      radius: 16,
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          for (final r in ChartRange.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.read<DetailCubit>().select(r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: r == range ? AppColors.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    r.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: r == range ? AppColors.onAccent : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DetailCubit>().state;
    final points = state.points;
    Widget body;
    if (state.failed && !state.loading) {
      body = Center(
        child: TextButton(
          onPressed: context.read<DetailCubit>().retry,
          child: const Text(
            'Grafikni yuklab bo‘lmadi · Qayta urinish',
            style: TextStyle(color: AppColors.muted),
          ),
        ),
      );
    } else if (points.length < 2) {
      body = const Center(
        child: SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    } else {
      body = AnimatedOpacity(
        opacity: state.loading ? .35 : 1,
        duration: const Duration(milliseconds: 200),
        child: RateChart(
          points: points,
          interactive: !state.loading,
          padding: 10,
        ),
      );
    }

    final labels = <String>[];
    if (points.length >= 2) {
      for (var i = 0; i < 4; i++) {
        labels.add(
          Fmt.shortDate(points[((points.length - 1) * i / 3).round()].date),
        );
      }
    }

    return Glass(
      radius: 24,
      color: const Color(0x06FFFFFF),
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
      child: Column(
        children: [
          SizedBox(height: 190, child: body),
          const SizedBox(height: 6),
          SizedBox(
            height: 14,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final l in labels)
                    Text(l, style: AppText.caption.copyWith(fontSize: 11.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<DetailCubit>().state;
    Widget cell(String label, double? v) => Expanded(
      child: Glass(
        radius: 18,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.caption),
            const SizedBox(height: 4),
            v == null
                ? const Skeleton(width: 70, height: 15)
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      Fmt.number(v),
                      style: AppText.body.copyWith(fontSize: 15),
                    ),
                  ),
          ],
        ),
      ),
    );
    final ready = s.points.length >= 2;
    return Row(
      children: [
        cell('Min', ready ? s.min : null),
        const SizedBox(width: 10),
        cell('O‘rtacha', ready ? s.average : null),
        const SizedBox(width: 10),
        cell('Max', ready ? s.max : null),
      ],
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 14.5),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
          ),
        ],
      ),
    );
  }
}
