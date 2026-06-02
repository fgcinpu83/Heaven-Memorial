import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/mood_entity.dart';

class MoodChart extends StatelessWidget {
  const MoodChart({
    super.key,
    required this.moodHistory,
    this.dayCount = 14,
  });

  final List<MoodEntity> moodHistory;
  final int dayCount;

  @override
  Widget build(BuildContext context) {
    if (moodHistory.isEmpty) {
      return const Center(
        child: Text(
          'No mood data yet.\nLog your first entry!',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    final days = AppDateUtils.lastNDays(dayCount);
    final spots = _buildSpots(days);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Mood trend – last $dayCount days',
            style: AppTextStyles.labelMedium),
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: LineChart(
            LineChartData(
              minY: 0.5,
              maxY: 5.5,
              gridData: FlGridData(
                drawHorizontalLine: true,
                drawVerticalLine: false,
                horizontalInterval: 1,
                getDrawingHorizontalLine: (_) => const FlLine(
                  color: AppColors.divider,
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    interval: 1,
                    getTitlesWidget: (value, _) {
                      final emojis = ['', '😢', '😔', '😐', '🙂', '😊'];
                      final idx = value.toInt();
                      if (idx < 1 || idx > 5) {
                        return const SizedBox.shrink();
                      }
                      return Text(emojis[idx], style: const TextStyle(fontSize: 10));
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: (dayCount / 4).ceilToDouble(),
                    getTitlesWidget: (value, _) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= days.length) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        AppDateUtils.formatChartLabel(days[idx]),
                        style: AppTextStyles.labelSmall,
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: AppColors.primary,
                  barWidth: 2.5,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, _, __, ___) =>
                        FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.moodColor(spot.y.toInt()),
                          strokeWidth: 1.5,
                          strokeColor: Colors.white,
                        ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withOpacity(0.15),
                        AppColors.primary.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<FlSpot> _buildSpots(List<DateTime> days) {
    final spots = <FlSpot>[];
    for (var i = 0; i < days.length; i++) {
      final day = days[i];
      final entry = moodHistory.where((m) {
        final d = m.recordedAt.toLocal();
        return d.year == day.year && d.month == day.month && d.day == day.day;
      }).firstOrNull;
      if (entry != null) {
        spots.add(FlSpot(i.toDouble(), entry.moodScore.toDouble()));
      }
    }
    return spots;
  }
}
