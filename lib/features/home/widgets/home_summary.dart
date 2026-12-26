import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/labeled_amount.dart';

/// Ringkasan di Beranda: saldo saat ini, serta uang masuk dan keluar hari ini.
class HomeSummary extends StatelessWidget {
  /// Saldo saat ini dalam rupiah.
  final int currentBalance;

  /// Total uang masuk hari ini.
  final int todayMoneyIn;

  /// Total uang keluar hari ini.
  final int todayMoneyOut;

  const HomeSummary({
    super.key,
    required this.currentBalance,
    required this.todayMoneyIn,
    required this.todayMoneyOut,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spacing),
            child: Column(
              children: [
                const Text(AppStrings.currentBalance),
                Text(
                  formatRupiah(currentBalance),
                  style: const TextStyle(
                    fontSize: AppSizes.balanceFont,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spacing),
        _TodayRow(
          label: AppStrings.todayMoneyIn,
          amount: todayMoneyIn,
          color: AppColors.income,
        ),
        const SizedBox(height: AppSizes.spacing / 2),
        _TodayRow(
          label: AppStrings.todayMoneyOut,
          amount: todayMoneyOut,
          color: AppColors.expense,
        ),
      ],
    );
  }
}

/// Satu baris ringkasan hari ini: label di kiri, nominal berwarna di kanan.
class _TodayRow extends StatelessWidget {
  final String label;
  final int amount;
  final Color color;

  const _TodayRow({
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
