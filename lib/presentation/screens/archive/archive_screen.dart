import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/theme/app_theme.dart';
import 'package:currency_app/core/utils/formatters.dart';
import 'package:currency_app/domain/model/currency.dart';
import 'package:currency_app/presentation/screens/detail/detail_screen.dart';
import 'package:currency_app/presentation/screens/home/home_bloc.dart';
import 'package:currency_app/presentation/widgets/currency_tile.dart';
import 'package:currency_app/presentation/widgets/glass.dart';
import 'package:currency_app/presentation/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'archive_cubit.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  Future<void> _pickDate(BuildContext context, DateTime current) async {
    final cubit = context.read<ArchiveCubit>();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: ArchiveCubit.firstDate,
      lastDate: DateTime.now(),
      helpText: 'Sanani tanlang',
      cancelText: 'Bekor qilish',
      confirmText: 'Tanlash',
    );
    if (picked != null) cubit.load(picked);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ArchiveCubit>().state;
    final home = context.watch<HomeBloc>().state;
    final today = home is HomeSuccess ? home : null;
    final bottom = MediaQuery.paddingOf(context).bottom + 110;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tarixiy kurslar', style: AppText.caption),
                  const SizedBox(height: 2),
                  Text('Arxiv', style: AppText.h1),
                  const SizedBox(height: 18),
                  _MonthBar(
                    date: state.date,
                    onPrev: () => context.read<ArchiveCubit>().shiftWeek(-1),
                    onNext: () => context.read<ArchiveCubit>().shiftWeek(1),
                    onTitle: () => _pickDate(context, state.date),
                  ),
                  const SizedBox(height: 12),
                  _WeekStrip(
                    selected: state.date,
                    onSelect: (d) => context.read<ArchiveCubit>().load(d),
                  ),
                  const SizedBox(height: 14),
                  _SelectedBanner(state: state),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Text('Kurslar', style: AppText.body),
                        const Spacer(),
                        if (!state.loading && !state.failed)
                          Text(
                            '${state.currencies.length} ta',
                            style: AppText.caption,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ),
        if (state.failed)
          SliverToBoxAdapter(
            child: ErrorView(
              message: 'Bu sana uchun kurslarni yuklab bo‘lmadi.',
              onRetry: context.read<ArchiveCubit>().retry,
            ),
          )
        else if (state.loading && state.currencies.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(child: SkeletonList()),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, bottom),
            sliver: SliverOpacity(
              opacity: state.loading ? .4 : 1,
              sliver: SliverList.builder(
                itemCount: state.currencies.length,
                itemBuilder: (context, i) {
                  final past = state.currencies[i];
                  final now = today?.byCode(past.code);
                  return _ArchiveTile(past: past, now: now);
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ArchiveTile extends StatelessWidget {
  const _ArchiveTile({required this.past, required this.now});

  final Currency past;

  final Currency? now;

  @override
  Widget build(BuildContext context) {
    final percent = now == null || past.rate == 0
        ? 0.0
        : (now!.rate - past.rate) / past.rate * 100;
    return CurrencyTile(
      code: past.code,
      subtitle: now == null ? past.nameUz : 'Bugun: ${Fmt.number(now!.rate)}',
      rate: past.rate,
      percent: percent,
      onTap: now == null
          ? null
          : () => Navigator.of(context).push(DetailScreen.route(now!)),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({
    required this.date,
    required this.onPrev,
    required this.onNext,
    required this.onTitle,
  });

  final DateTime date;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onTitle;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final canNext = date.isBefore(DateTime(now.year, now.month, now.day));
    return Row(
      children: [
        IconButton(
          onPressed: onPrev,
          tooltip: 'Oldingi hafta',
          icon: const Icon(Icons.chevron_left_rounded, color: AppColors.muted),
        ),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTitle,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                '${Fmt.monthsTitle[date.month - 1]} ${date.year}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: canNext ? onNext : null,
          tooltip: 'Keyingi hafta',
          icon: Icon(
            Icons.chevron_right_rounded,
            color: canNext ? AppColors.muted : AppColors.line,
          ),
        ),
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.selected, required this.onSelect});

  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final monday = selected.subtract(Duration(days: selected.weekday - 1));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Row(
      children: [
        for (var i = 0; i < 7; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Builder(
              builder: (context) {
                final day = monday.add(Duration(days: i));
                final isSelected = day == selected;
                final isFuture = day.isAfter(today);
                return Opacity(
                  opacity: isFuture ? .3 : 1,
                  child: GestureDetector(
                    onTap: isFuture ? null : () => onSelect(day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accent : AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : AppColors.cardBorder,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            Fmt.weekdays[i],
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? const Color(0xBF121212)
                                  : AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.onAccent
                                  : AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _SelectedBanner extends StatelessWidget {
  const _SelectedBanner({required this.state});
  final ArchiveState state;

  @override
  Widget build(BuildContext context) {
    final effective = state.effectiveDate;
    final shifted =
        effective != null && !state.loading && effective != state.date;
    final weekend = state.date.weekday >= DateTime.saturday;
    final note = !shifted
        ? 'bugungi kurs bilan solishtirilgan'
        : weekend
        ? 'Dam olish kuni — ${Fmt.dotDate(effective)} dagi kurs ko‘rsatilmoqda'
        : '${Fmt.dotDate(effective)} da belgilangan kurs amal qilgan';
    return Glass(
      radius: 22,
      color: const Color(0x991C1C1C),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tanlangan sana', style: AppText.caption),
            const SizedBox(height: 3),
            Text(
              Fmt.longDate(state.date),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(note, style: AppText.caption),
          ],
        ),
      ),
    );
  }
}
