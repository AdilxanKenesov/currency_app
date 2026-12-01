import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:currency_app/core/theme/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class FlagAvatar extends StatelessWidget {
  const FlagAvatar({super.key, required this.code, this.size = 42});

  final String code;
  final double size;

  static String? countryFor(String code) {
    if (code == 'EUR' || code == 'XDR' || code.length < 2) return null;
    return code.substring(0, 2);
  }

  @override
  Widget build(BuildContext context) {
    final country = countryFor(code);
    Widget child;
    if (code == 'EUR') {
      child = const CustomPaint(painter: _EuFlagPainter(), size: Size.infinite);
    } else if (country == null) {
      child = _Fallback(code: code, size: size);
    } else {
      final url = 'https://flagsapi.com/$country/flat/64.png';
      final fallback = _Fallback(code: code, size: size);
      child = Transform.scale(
        scale: 1.45,
        child: kIsWeb
            ? Image.network(
                url,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                errorBuilder: (_, _, _) => fallback,
              )
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 150),
                placeholder: (_, _) =>
                    const ColoredBox(color: Color(0xFF2A2A2A)),
                errorWidget: (_, _, _) => fallback,
              ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF2A2A2A),
        boxShadow: [BoxShadow(color: Color(0x14FFFFFF), spreadRadius: 1)],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.code, required this.size});
  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        code == 'XDR' ? 'SDR' : code,
        style: TextStyle(
          fontSize: size * .28,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
    );
  }
}

class _EuFlagPainter extends CustomPainter {
  const _EuFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF003399),
    );
    final star = Paint()..color = const Color(0xFFFFCC00);
    final c = size.center(Offset.zero);
    final ring = size.shortestSide * .3;
    final dot = size.shortestSide * .045;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * ring, dot, star);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
