import 'package:currency_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import 'globe.dart';

class GlobePlacement {
  const GlobePlacement(this.left, this.top, this.size);
  final double left;
  final double top;
  final double size;

  static const home = GlobePlacement(-65, -170, 520);
  static const converter = GlobePlacement(120, -190, 440);
  static const archive = GlobePlacement(-160, -210, 460);
  static const settings = GlobePlacement(110, -200, 440);
  static const detail = GlobePlacement(120, -190, 440);
}

class GlobeBackdrop extends StatelessWidget {
  const GlobeBackdrop({
    super.key,
    required this.placement,
    required this.child,
  });

  final GlobePlacement placement;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: LayoutBuilder(
        builder: (context, box) {
          final k = box.maxWidth / 390;
          final topInset = MediaQuery.paddingOf(context).top - 48;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 750),
                curve: Curves.easeInOutCubic,
                left: placement.left * k,
                top: placement.top * k + topInset.clamp(0, 100),
                width: placement.size * k,
                height: placement.size * k,
                child: Globe(animate: !reduceMotion),
              ),
              const Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, .38, .62, 1],
                        colors: [
                          Color(0x00141414),
                          Color(0x00141414),
                          Color(0xEB181818),
                          Color(0xFF1C1C1C),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(child: child),
            ],
          );
        },
      ),
    );
  }
}
