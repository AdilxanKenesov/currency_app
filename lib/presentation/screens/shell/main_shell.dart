import 'package:currency_app/presentation/screens/archive/archive_screen.dart';
import 'package:currency_app/presentation/screens/converter/converter_screen.dart';
import 'package:currency_app/presentation/screens/home/home_screen.dart';
import 'package:currency_app/presentation/screens/settings/settings_screen.dart';
import 'package:currency_app/presentation/widgets/glass_nav_bar.dart';
import 'package:currency_app/presentation/widgets/globe/globe_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'nav_cubit.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _items = [
    NavItem('Kurslar', Icons.show_chart_rounded),
    NavItem('Konvertor', Icons.swap_horiz_rounded),
    NavItem('Arxiv', Icons.history_rounded),
    NavItem('Sozlamalar', Icons.settings_outlined),
  ];

  static const _placements = {
    AppTab.rates: GlobePlacement.home,
    AppTab.converter: GlobePlacement.converter,
    AppTab.archive: GlobePlacement.archive,
    AppTab.settings: GlobePlacement.settings,
  };

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<NavCubit>().state;
    return PopScope(
      canPop: tab == AppTab.rates,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.read<NavCubit>().go(AppTab.rates);
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: GlobeBackdrop(
          placement: _placements[tab]!,
          child: Stack(
            children: [
              Positioned.fill(
                child: IndexedStack(
                  index: tab.index,
                  children: const [
                    HomeScreen(),
                    ConverterScreen(),
                    ArchiveScreen(),
                    SettingsScreen(),
                  ],
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: MediaQuery.paddingOf(context).bottom + 14,
                child: GlassNavBar(
                  items: _items,
                  index: tab.index,
                  onChanged: (i) {
                    HapticFeedback.selectionClick();
                    FocusScope.of(context).unfocus();
                    context.read<NavCubit>().go(AppTab.values[i]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
