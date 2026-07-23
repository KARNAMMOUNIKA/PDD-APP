import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RiskMeter extends StatelessWidget {
  final String score;
  const RiskMeter({super.key, required this.score});

  Color get _color {
    switch (score) {
      case 'Critical':
        return AppColors.colorCritical;
      case 'High':
        return AppColors.colorHigh;
      case 'Moderate':
        return AppColors.colorWarning;
      default:
        return AppColors.colorSuccess;
    }
  }

  double get _angle {
    switch (score) {
      case 'Critical':
        return 60;
      case 'High':
        return 20;
      case 'Moderate':
        return -20;
      default:
        return -60;
    }
  }

  String get _description {
    switch (score) {
      case 'Critical':
        return 'CRITICAL: Severe allergies combined with cardiac/asthmatic conditions. Immediate attention.';
      case 'High':
        return 'High clinical oversight required. Severe individual chronic conditions detected.';
      case 'Moderate':
        return 'Controlled chronic conditions. Active medication management required.';
      default:
        return 'Patient is stable with normal indicators. Standard care procedures apply.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'SEVERITY INDICATOR',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 220,
          height: 140,
          child: CustomPaint(
            painter: _GaugePainter(angle: _angle, needleColor: _color),
            child: Align(
              alignment: const Alignment(0, 0.85),
              child: Text(
                score.toUpperCase(),
                style: TextStyle(
                  color: _color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  shadows: [Shadow(color: _color.withOpacity(0.5), blurRadius: 8)],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _color.withOpacity(0.07),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _color.withOpacity(0.2)),
          ),
          child: Text(
            _description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double angle;
  final Color needleColor;

  _GaugePainter({required this.angle, required this.needleColor});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height - 20;
    const radius = 90.0;

    // Background track
    final bgPaint = Paint()
      ..color = const Color(0xFF1F2937)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      pi, pi, false, bgPaint,
    );

    // Gradient track using segments
    final colors = [
      AppColors.colorSuccess,
      AppColors.colorWarning,
      AppColors.colorHigh,
      AppColors.colorCritical,
    ];
    for (int i = 0; i < 4; i++) {
      final segPaint = Paint()
        ..color = colors[i].withOpacity(0.85)
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.butt
        ..style = PaintingStyle.stroke;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        pi + (i * pi / 4),
        pi / 4,
        false,
        segPaint,
      );
    }

    // Center pin
    final pinPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(cx, cy), 8, pinPaint);
    final pinInner = Paint()..color = needleColor;
    canvas.drawCircle(Offset(cx, cy), 4, pinInner);

    // Needle
    final needleRad = (angle - 90) * pi / 180;
    final needlePaint = Paint()
      ..color = needleColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2);

    final needleTip = Offset(
      cx + (radius - 20) * cos(needleRad),
      cy + (radius - 20) * sin(needleRad),
    );

    canvas.drawLine(Offset(cx, cy), needleTip, needlePaint);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.angle != angle || old.needleColor != needleColor;
}
