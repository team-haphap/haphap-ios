import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// 합격 인증 첨부 영역의 점선 테두리 상자(gray100 배경, gray200 점선, 12 모서리).
class RegisterDashedBox extends StatelessWidget {
  const RegisterDashedBox({
    super.key,
    required this.child,
    this.height,
    this.width = double.infinity,
    this.radius = 12,
    this.gap = 3,
  });

  final Widget child;
  final double? height;
  final double width;
  final double radius;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRRectPainter(radius: radius, gap: gap),
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({required this.radius, required this.gap});

  final double radius;
  final double gap;
  static const _dash = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.drawRRect(rrect, Paint()..color = AppColors.gray100);

    final paint = Paint()
      ..color = AppColors.gray200
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(rrect.deflate(0.5));
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), paint);
        distance += _dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.gap != gap;
}
