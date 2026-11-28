import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class BarChartItem {
  final String label;
  final double value;
  final double maxValue;
  final Color? color;

  const BarChartItem({
    required this.label,
    required this.value,
    this.maxValue = 100,
    this.color,
  });
}

class CustomBarChart extends StatelessWidget {
  final List<BarChartItem> items;
  final double height;

  const CustomBarChart({
    super.key,
    required this.items,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: items.map((item) {
          final percentage = (item.value / item.maxValue).clamp(0.0, 1.0);
          final barColor = item.color ?? AppColors.secondary;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    item.value.toStringAsFixed(0),
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(
                          width: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        FractionallySizedBox(
                          heightFactor: percentage,
                          child: Container(
                            width: 24,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  barColor.withOpacity(0.8),
                                  barColor,
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.label,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CustomTrendLineChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double height;

  const CustomTrendLineChart({
    super.key,
    required this.values,
    required this.labels,
    this.height = 140,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrendPainter(values: values),
        child: Padding(
          padding: const EdgeInsets.only(top: 110),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels.map((l) {
              return Text(
                l,
                style: AppTextStyles.caption.copyWith(fontSize: 10),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<double> values;

  _TrendPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final linePaint = Paint()
      ..color = AppColors.secondary
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final dotBorderPaint = Paint()
      ..color = AppColors.secondary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.secondary.withOpacity(0.2),
          AppColors.secondary.withOpacity(0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height - 30));

    final double availableHeight = size.height - 35;
    final double stepX = size.width / (values.length - 1);

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < values.length; i++) {
      final double normalizedY = (1.0 - (values[i] / 100.0).clamp(0.0, 1.0)) * availableHeight;
      final double x = i * stepX;
      final double y = normalizedY + 10;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height - 25);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height - 25);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    // Draw dots
    for (int i = 0; i < values.length; i++) {
      final double normalizedY = (1.0 - (values[i] / 100.0).clamp(0.0, 1.0)) * availableHeight;
      final double x = i * stepX;
      final double y = normalizedY + 10;

      canvas.drawCircle(Offset(x, y), 4.5, dotPaint);
      canvas.drawCircle(Offset(x, y), 4.5, dotBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) => true;
}

class CircularScoreProgress extends StatelessWidget {
  final double score;
  final double maxScore;
  final double size;
  final double strokeWidth;

  const CircularScoreProgress({
    super.key,
    required this.score,
    this.maxScore = 100,
    this.size = 90,
    this.strokeWidth = 8,
  });

  @override
  Widget build(BuildContext context) {
    final double percentage = (score / maxScore).clamp(0.0, 1.0);
    final Color progressColor = score >= 85
        ? AppColors.success
        : (score >= 70 ? AppColors.warning : AppColors.danger);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: 1.0,
            strokeWidth: strokeWidth,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF1F5F9)),
          ),
          CircularProgressIndicator(
            value: percentage,
            strokeWidth: strokeWidth,
            strokeCap: StrokeCap.round,
            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                score.toStringAsFixed(0),
                style: AppTextStyles.heading2.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.28,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '/${maxScore.toInt()}',
                style: AppTextStyles.caption.copyWith(
                  fontSize: size * 0.12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

