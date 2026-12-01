import 'package:flutter/material.dart';

abstract final class AppColors {
  static const page = Color(0xFF111111);
  static const bgTop = Color(0xFF141414);
  static const bgBottom = Color(0xFF1D1D1D);

  static const text = Color(0xFFEDEDED);
  static const muted = Color(0xFF77777A);

  static const card = Color(0x09FFFFFF);
  static const cardBorder = Color(0x12FFFFFF);
  static const hero = Color(0x8C1C1C1C);
  static const heroBorder = Color(0x17FFFFFF);
  static const line = Color(0x0EFFFFFF);
  static const key = Color(0x08FFFFFF);
  static const pill = Color(0x0DFFFFFF);
  static const navBg = Color(0xB8181818);
  static const navActive = Color(0x14FFFFFF);

  static const accent = Color(0xFFEDEDED);
  static const onAccent = Color(0xFF121212);

  static const up = Color(0xFF9FD8B8);
  static const down = Color(0xFFE3A1A1);

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bgBottom],
  );
}
