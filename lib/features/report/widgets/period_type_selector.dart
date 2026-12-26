import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../data/models/report_models.dart';

/// Tiga tombol besar untuk memilih jenis laporan: Harian, Mingguan, Bulanan.
class PeriodTypeSelector extends StatelessWidget {
  /// Jenis laporan yang sedang dipilih.
  final ReportPeriodType selected;

  /// Dipanggil saat owner memilih jenis lain.
  final void Function(ReportPeriodType type) onSelected;

  const PeriodTypeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ReportPeriodType>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
        textStyle: const TextStyle(
          fontSize: AppSizes.bodyFont,
          fontWeight: FontWeight.bold,
        ),
      ),
      segments: const [
        ButtonSegment(
          value: ReportPeriodType.daily,
          label: Text(AppStrings.periodDaily),
        ),
        ButtonSegment(
          value: ReportPeriodType.weekly,
          label: Text(AppStrings.periodWeekly),
        ),
        ButtonSegment(
          value: ReportPeriodType.monthly,
          label: Text(AppStrings.periodMonthly),
        ),
      ],
      selected: {selected},
      onSelectionChanged: (values) => onSelected(values.first),
    );
  }
}
