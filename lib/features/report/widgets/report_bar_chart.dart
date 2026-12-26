import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../data/models/report_models.dart';
import 'period_labels.dart';

/// Grafik batang uang masuk (hijau) lawan uang keluar (merah).
///
/// Satu kelompok batang per hari (mingguan), per minggu (bulanan), atau satu
/// kelompok saja (harian). Menyentuh batang menampilkan nominalnya.
class ReportBarChart extends StatelessWidget {
  final ReportData report;

  const ReportBarChart({super.key, required this.report});

  /// Nilai tertinggi di antara semua batang, dipakai untuk tinggi grafik.
  double _highestValue() {
    var highest = 0;
    for (final bucket in report.buckets) {
      highest = max(highest, max(bucket.moneyIn, bucket.moneyOut));
    }
    return highest.toDouble();
  }

  /// Satu batang berwarna.
  BarChartRodData _rod(int value, Color color) {
    return BarChartRodData(
      toY: value.toDouble(),
      color: color,
      width: report.buckets.length > 5 ? 10 : 24,
      borderRadius: BorderRadius.circular(2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final type = report.period.type;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.chartTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSizes.spacing / 2),
        const Text(
          AppStrings.chartLegendIn,
          style: TextStyle(
            color: AppColors.income,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          AppStrings.chartLegendOut,
          style: TextStyle(
            color: AppColors.expense,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSizes.spacing),
        SizedBox(
          height: 260,
          child: BarChart(
            BarChartData(
              maxY: _highestValue() * 1.2,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(drawVerticalLine: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(),
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    getTitlesWidget: (value, meta) {
                      final bucket = report.buckets[value.toInt()];
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          reportBucketLabel(type, bucket),
                          style: const TextStyle(fontSize: 14),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      formatRupiah(rod.toY.round()),
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ),
              barGroups: [
                for (var index = 0; index < report.buckets.length; index++)
                  BarChartGroupData(
                    x: index,
                    barRods: [
                      _rod(report.buckets[index].moneyIn, AppColors.income),
                      _rod(report.buckets[index].moneyOut, AppColors.expense),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
