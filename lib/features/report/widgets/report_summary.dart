import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/labeled_amount.dart';
import '../../../data/models/report_models.dart';

/// Ringkasan laporan: total masuk, total keluar, selisih, dan saldo akhir.
class ReportSummary extends StatelessWidget {
  final ReportData report;

  const ReportSummary({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final difference = report.difference;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacing),
        child: Column(
          children: [
            _SummaryRow(
              label: AppStrings.reportTotalIn,
              amount: report.totalMoneyIn,
              color: AppColors.income,
            ),
            const SizedBox(height: AppSizes.spacing / 2),
            _SummaryRow(
              label: AppStrings.reportTotalOut,
              amount: report.totalMoneyOut,
              color: AppColors.expense,
            ),
            const Divider(height: AppSizes.spacing * 1.5),
            _SummaryRow(
              label: AppStrings.reportDifference,
              amount: difference,
              color: difference < 0 ? AppColors.expense : AppColors.income,
            ),
            const SizedBox(height: AppSizes.spacing / 2),
            _SummaryRow(
              label: AppStrings.reportClosingBalance,
              amount: report.closingBalance,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu baris ringkasan: label di kiri, nominal berwarna di kanan.
class _SummaryRow extends StatelessWidget {
  final String label;
  final int amount;
  final Color color;

  const _SummaryRow({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledAmount(
      label: label,
      value: formatRupiah(amount),
      valueStyle: TextStyle(fontWeight: FontWeight.bold, color: color),
    );
  }
}
