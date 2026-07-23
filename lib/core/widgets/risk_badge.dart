import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RiskBadge extends StatelessWidget {
  final String riskLevel;
  final double? fontSize;

  const RiskBadge({super.key, required this.riskLevel, this.fontSize});

  Color get _color {
    switch (riskLevel.toLowerCase()) {
      case 'critical':
        return AppColors.colorCritical;
      case 'high':
        return AppColors.colorHigh;
      case 'moderate':
        return AppColors.colorWarning;
      default:
        return AppColors.colorSuccess;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _color.withOpacity(0.35)),
      ),
      child: Text(
        riskLevel.toUpperCase(),
        style: TextStyle(
          color: _color,
          fontSize: fontSize ?? 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
