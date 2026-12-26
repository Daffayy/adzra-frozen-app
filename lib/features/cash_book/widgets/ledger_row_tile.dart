import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/describe_transaction.dart';
import '../../../core/formatters.dart';
import '../../../data/models/ledger_models.dart';

/// Satu baris Buku Kas: tanggal, keterangan, uang masuk atau keluar, dan saldo.
class LedgerRowTile extends StatelessWidget {
  final LedgerRow row;

  /// Dipanggil saat baris ditekan. `null` berarti baris tidak bisa ditekan.
  final VoidCallback? onTap;

  const LedgerRowTile({super.key, required this.row, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isMoneyIn = row.moneyIn > 0;
    final amountText = isMoneyIn
        ? '+ ${formatRupiah(row.moneyIn)}'
        : '- ${formatRupiah(row.moneyOut)}';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spacing,
          vertical: AppSizes.spacing / 2,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDate(row.transaction.date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(describeTransaction(row.transaction)),
                ],
              ),
            ),
            // Flexible: kalau nominal panjang, tulisannya turun ke baris berikutnya.
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amountText,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isMoneyIn ? AppColors.income : AppColors.expense,
                    ),
                  ),
                  Text(
                    '${AppStrings.balanceLabel}: ${formatRupiah(row.balance)}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
