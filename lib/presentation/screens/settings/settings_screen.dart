import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/theme/app_theme.dart';
import 'package:currency_app/presentation/screens/home/home_bloc.dart';
import 'package:currency_app/presentation/widgets/currency_picker_sheet.dart';
import 'package:currency_app/presentation/widgets/flag_avatar.dart';
import 'package:currency_app/presentation/widgets/glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final bottom = MediaQuery.paddingOf(context).bottom + 110;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 10,
        20,
        bottom,
      ),
      children: [
        Text('Ilova sozlamalari', style: AppText.caption),
        const SizedBox(height: 2),
        Text('Sozlamalar', style: AppText.h1),
        const SizedBox(height: 22),

        const _SectionTitle('Ko‘rinish'),
        _Group(
          children: [
            _Row(
              title: 'Asosiy valyuta',
              subtitle: 'Bosh ekrandagi katta kartada ko‘rinadi',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FlagAvatar(code: settings.heroCode, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    settings.heroCode,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.muted,
                  ),
                ],
              ),
              onTap: () async {
                final home = context.read<HomeBloc>().state;
                if (home is! HomeSuccess) return;
                final cubit = context.read<SettingsCubit>();
                final code = await showCurrencyPicker(
                  context,
                  currencies: home.currencies,
                  selected: settings.heroCode,
                  includeUzs: false,
                );
                if (code != null) cubit.setHeroCode(code);
              },
            ),
          ],
        ),
        const SizedBox(height: 22),

        const _SectionTitle('Ma’lumot'),
        _Group(
          children: [
            const _Row(
              title: 'Ma’lumot manbai',
              subtitle: 'O‘zbekiston Respublikasi Markaziy banki (cbu.uz)',
            ),
            _Row(
              title: 'Maxfiylik siyosati',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.muted,
              ),
              onTap: () => _showPrivacy(context),
            ),
          ],
        ),
      ],
    );
  }

  void _showPrivacy(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Maxfiylik siyosati',
              style: AppText.h1.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 14),
            const Text(
              '• Ilova hech qanday shaxsiy ma’lumot to‘plamaydi va hisob talab qilmaydi.\n'
              '• Valyuta kurslari ochiq manba — cbu.uz dan olinadi.\n'
              '• Bayroq rasmlari flagsapi.com dan yuklanadi.\n'
              '• Sozlamalar va oxirgi kurslar faqat qurilmangizda saqlanadi.\n'
              '• Ilovada reklama va kuzatuv (tracking) vositalari yo‘q.',
              style: TextStyle(
                color: AppColors.text,
                height: 1.6,
                fontSize: 14.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text,
      style: AppText.caption.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 22,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.line,
                indent: 16,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, this.subtitle, this.trailing, this.onTap});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(subtitle!, style: AppText.caption),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
      ),
    );
  }
}
