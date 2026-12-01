import 'dart:async';

import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/theme/app_theme.dart';
import 'package:currency_app/core/utils/formatters.dart';
import 'package:currency_app/domain/model/chart_range.dart';
import 'package:currency_app/domain/model/currency.dart';
import 'package:currency_app/domain/model/rate_point.dart';
import 'package:currency_app/domain/repository/currency_repository.dart';
import 'package:currency_app/presentation/screens/detail/detail_screen.dart';
import 'package:currency_app/presentation/screens/settings/settings_cubit.dart';
import 'package:currency_app/presentation/widgets/change_label.dart';
import 'package:currency_app/presentation/widgets/currency_picker_sheet.dart';
import 'package:currency_app/presentation/widgets/currency_tile.dart';
import 'package:currency_app/presentation/widgets/flag_avatar.dart';
import 'package:currency_app/presentation/widgets/glass.dart';
import 'package:currency_app/presentation/widgets/rate_chart.dart';
import 'package:currency_app/presentation/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'home_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const favorites = ['USD', 'EUR', 'RUB', 'GBP'];

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  Future<void> _refresh() {
    final done = Completer<void>();
    context.read<HomeBloc>().add(RefreshCurrenciesEvent(done));
    return done.future;
  }

  void _open(Currency c) => Navigator.of(context).push(DetailScreen.route(c));

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom + 110;
    final heroCode = context.select((SettingsCubit c) => c.state.heroCode);
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.onAccent,
          backgroundColor: AppColors.accent,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverSafeArea(
                bottom: false,
                sliver: SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  sliver: SliverToBoxAdapter(child: _Header(state: state)),
                ),
              ),
              ..._body(state, bottom, heroCode),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _body(HomeState state, double bottom, String heroCode) {
    if (state is HomeFailure) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: ErrorView(
              message: state.errorMessage,
              onRetry: () =>
                  context.read<HomeBloc>().add(LoadCurrenciesEvent()),
            ),
          ),
        ),
      ];
    }
    if (state is! HomeSuccess) {
      return [
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                Skeleton(height: 230, radius: 26),
                SizedBox(height: 14),
                Skeleton(height: 84, radius: 18),
                SizedBox(height: 14),
                SkeletonList(count: 4),
              ],
            ),
          ),
        ),
      ];
    }

    final hero = state.byCode(heroCode) ?? state.currencies.first;
    final favs = HomeScreen.favorites
        .where((c) => c != hero.code)
        .map(state.byCode)
        .whereType<Currency>()
        .take(3)
        .toList();

    final q = _query.trim().toLowerCase();
    final list = q.isEmpty
        ? state.currencies
        : state.currencies
              .where(
                (c) =>
                    c.code.toLowerCase().contains(q) ||
                    c.nameUz.toLowerCase().contains(q) ||
                    c.nameEn.toLowerCase().contains(q),
              )
              .toList();

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroCard(
                currency: hero,
                onTap: () => _open(hero),
                onLongPress: () async {
                  final settings = context.read<SettingsCubit>();
                  final code = await showCurrencyPicker(
                    context,
                    currencies: state.currencies,
                    selected: hero.code,
                    includeUzs: false,
                  );
                  if (code != null) settings.setHeroCode(code);
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (var i = 0; i < favs.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _FavChip(
                        currency: favs[i],
                        onTap: () => _open(favs[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(color: AppColors.text),
                textInputAction: TextInputAction.search,
                decoration: searchFieldDecoration(),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Text(
                      q.isEmpty ? 'Barcha valyutalar' : 'Qidiruv natijalari',
                      style: AppText.body,
                    ),
                    const Spacer(),
                    Text('${list.length} ta', style: AppText.caption),
                  ],
                ),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
      if (list.isEmpty)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: Text(
                'Hech narsa topilmadi',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
          ),
        ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, bottom),
        sliver: SliverList.builder(
          itemCount: list.length,
          itemBuilder: (context, i) {
            final c = list[i];
            return CurrencyTile(
              code: c.code,
              subtitle: c.nameUz,
              rate: c.rate,
              percent: c.diffPercent,
              onTap: () => _open(c),
            );
          },
        ),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    var caption = 'Markaziy bank';
    if (s is HomeSuccess && s.date != null) {
      caption = '${Fmt.longDate(s.date!)} · Markaziy bank';
      if (s.isOffline) caption += ' · oflayn';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(caption, style: AppText.caption),
        const SizedBox(height: 2),
        Text('Valyuta kurslari', style: AppText.h1),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.currency,
    required this.onTap,
    required this.onLongPress,
  });
  final Currency currency;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = currency;
    return GestureDetector(
      onLongPress: onLongPress,
      child: Glass(
        radius: 26,
        color: AppColors.hero,
        borderColor: AppColors.heroBorder,
        shadow: true,
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FlagAvatar(code: c.code, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${c.code} · ${c.nameUz}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _BigRate(rate: c.rate),
            const SizedBox(height: 4),
            Row(
              children: [
                ChangeLabel(percent: c.diffPercent, fontSize: 13),
                const SizedBox(width: 8),
                Text(
                  '${Fmt.signed(c.diff)} bugun',
                  style: AppText.caption.copyWith(fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(height: 64, child: _HeroSparkline(code: c.code)),
          ],
        ),
      ),
    );
  }
}

class _BigRate extends StatelessWidget {
  const _BigRate({required this.rate});
  final double rate;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: Fmt.number(rate), style: AppText.big()),
            TextSpan(
              text: ' so‘m',
              style: AppText.big(size: 16).copyWith(
                letterSpacing: 0,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSparkline extends StatefulWidget {
  const _HeroSparkline({required this.code});
  final String code;

  @override
  State<_HeroSparkline> createState() => _HeroSparklineState();
}

class _HeroSparklineState extends State<_HeroSparkline> {
  late Future<List<RatePoint>> _future = _load();

  Future<List<RatePoint>> _load() => context
      .read<CurrencyRepository>()
      .getHistory(widget.code, ChartRange.month);

  @override
  void didUpdateWidget(_HeroSparkline old) {
    super.didUpdateWidget(old);
    if (old.code != widget.code) _future = _load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RatePoint>>(
      future: _future,
      builder: (context, snap) {
        final points = snap.data ?? const [];
        return AnimatedOpacity(
          opacity: points.length > 1 ? 1 : 0,
          duration: const Duration(milliseconds: 400),
          child: RateChart(points: points),
        );
      },
    );
  }
}

class _FavChip extends StatelessWidget {
  const _FavChip({required this.currency, required this.onTap});
  final Currency currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 18,
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FlagAvatar(code: currency.code, size: 22),
          const SizedBox(height: 6),
          Text(
            currency.code,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Fmt.number(currency.rate),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
