import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:skycast/core/constants/app_colors.dart';

class WeatherChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> forecastData;
  final bool showDetails;

  const WeatherChartWidget({
    super.key,
    required this.forecastData,
    this.showDetails = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (forecastData.isEmpty) {
      return const SizedBox.shrink();
    }

    // Extract temperature data for the chart (max 7 days)
    final chartData = forecastData.take(7).toList();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252836) : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              (isDark ? const Color(0xFFf4a261) : AppColors.lightPrimaryButton)
                  .withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.lightShadow,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '7-Day Temperature Trend',
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.lightMainText,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: showDetails ? 250 : 150,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _getMaxTemp(chartData) + 5,
                minY: _getMinTemp(chartData) - 5,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) =>
                        (isDark
                                ? const Color(0xFF1a1a2e)
                                : AppColors.lightInputBg)
                            .withValues(alpha: 0.9),
                    tooltipPadding: const EdgeInsets.all(8),
                    tooltipMargin: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final day = chartData[groupIndex];
                      return BarTooltipItem(
                        '${day['day']}\n${rod.toY.toStringAsFixed(1)}°C',
                        TextStyle(
                          color: isDark
                              ? Colors.white
                              : AppColors.lightMainText,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= 0 &&
                            value.toInt() < chartData.length) {
                          final day = chartData[value.toInt()]['day'] as String;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              day.substring(0, 3), // First 3 letters of day
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.textLightGrey
                                    : AppColors.lightSecondaryText,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: showDetails,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}°',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.textLightGrey
                                : AppColors.lightSecondaryText,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: showDetails,
                  drawVerticalLine: false,
                  horizontalInterval: 5,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: (isDark ? Colors.white : AppColors.lightDivider)
                          .withValues(alpha: 0.1),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: chartData.asMap().entries.map((entry) {
                  final index = entry.key;
                  final data = entry.value;
                  final temp = (data['temp'] as num).toDouble();

                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: temp,
                        gradient: LinearGradient(
                          colors: [
                            isDark
                                ? const Color(0xFFf4a261)
                                : AppColors.lightPrimaryButton,
                            (isDark
                                    ? const Color(0xFFf4a261)
                                    : AppColors.lightPrimaryButton)
                                .withValues(alpha: 0.6),
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        width: showDetails ? 20 : 16,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          if (!showDetails)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  // Future: Show detailed chart in dialog or new screen
                },
                child: Text(
                  'VIEW DETAILS',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFf4a261)
                        : AppColors.lightPrimaryButton,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _getMaxTemp(List<Map<String, dynamic>> data) {
    return data
        .map((d) => (d['temp'] as num).toDouble())
        .reduce((a, b) => a > b ? a : b);
  }

  double _getMinTemp(List<Map<String, dynamic>> data) {
    return data
        .map((d) => (d['temp'] as num).toDouble())
        .reduce((a, b) => a < b ? a : b);
  }
}
