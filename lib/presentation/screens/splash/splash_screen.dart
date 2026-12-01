import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/theme/app_theme.dart';
import 'package:currency_app/presentation/screens/home/home_bloc.dart';
import 'package:currency_app/presentation/screens/shell/main_shell.dart';
import 'package:currency_app/presentation/widgets/glass.dart';
import 'package:currency_app/presentation/widgets/globe/globe.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _minDuration = Duration(milliseconds: 1800);

  late final Future<void> _minDelay = Future.delayed(_minDuration);
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _waitAndGo();
  }

  Future<void> _waitAndGo() async {
    final bloc = context.read<HomeBloc>();
    final loaded = bloc.stream
        .firstWhere((s) => s is HomeSuccess || s is HomeFailure)
        .timeout(const Duration(seconds: 12), onTimeout: () => bloc.state);
    final alreadyDone = bloc.state is HomeSuccess || bloc.state is HomeFailure;
    await Future.wait([_minDelay, if (!alreadyDone) loaded]);
    if (!mounted || _navigated) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, _, _) => const MainShell(),
        transitionsBuilder: (_, a, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.of(context).disableAnimations;
    final width = MediaQuery.sizeOf(context).width;
    final globeSize = width * .87;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SizedBox.expand(
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.square(
                dimension: globeSize,
                child: Globe(animate: animate),
              ),
              const Glass(
                radius: 24,
                color: Color(0xB81E1E1E),
                borderColor: Color(0x1AFFFFFF),
                shadow: true,
                child: SizedBox.square(
                  dimension: 96,
                  child: Icon(
                    Icons.swap_horiz_rounded,
                    size: 44,
                    color: Color(0xFFF2F2F2),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: MediaQuery.paddingOf(context).bottom + 64,
                child: Column(
                  children: [
                    Text(
                      'Kurs',
                      style: AppText.h1.copyWith(
                        fontSize: 22,
                        letterSpacing: -.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'O‘zbekiston Markaziy banki kurslari',
                      style: AppText.caption,
                    ),
                    const SizedBox(height: 22),
                    const SizedBox(
                      width: 120,
                      child: ClipRRect(
                        borderRadius: BorderRadius.all(Radius.circular(3)),
                        child: LinearProgressIndicator(
                          minHeight: 3,
                          color: Color(0xFFDADADA),
                          backgroundColor: Color(0x14FFFFFF),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
