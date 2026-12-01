import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/utils/formatters.dart';
import 'package:flutter/material.dart';

class ChangeLabel extends StatelessWidget {
  const ChangeLabel({super.key, required this.percent, this.fontSize = 12.5});

  final double percent;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final up = percent >= 0;
    return Text(
      '${up ? '▲' : '▼'} ${Fmt.percent(percent)}',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: up ? AppColors.up : AppColors.down,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
