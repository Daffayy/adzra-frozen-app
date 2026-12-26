import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/labeled_amount.dart';
import '../../../data/models/ledger_models.dart';
import 'ledger_row_tile.dart';
import 'opening_balance_card.dart';

/// Isi daftar Buku Kas satu bulan: saldo awal, baris transaksi, dan saldo akhir.
class CashBookContent extends StatelessWidget {
  /// Data Buku Kas yang ditampilkan.
  final CashBookMonth month;

  /// Dipanggil saat tombol Ubah saldo awal ditekan.
  final VoidCallback onEditOpeningBalance;

  /// Dipanggil saat baris transaksi ditekan.
  final void Function(LedgerRow row) onRowTap;

  const CashBookContent({
    super.key,
    required this.month,
    required this.onEditOpeningBalance,
    required this.onRowTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSizes.spacing),
      children: [
        OpeningBalanceCard(
          openingBalance: month.openingBalance,
          isSetByOwner: month.isOpeningBalanceSet,
          onEdit: onEditOpeningBalance,
        ),
        const SizedBox(height: AppSizes.spacing),
        if (month.rows.isEmpty)
          const Padding(
            padding: EdgeInsets.all(AppSizes.spacing),
            child: Text(AppStrings.emptyMonth, textAlign: TextAlign.center),
          )
        else
          for (final row in month.rows) ...[
            LedgerRowTile(row: row, onTap: () => onRowTap(row)),
            const Divider(height: 1),
          ],
        const SizedBox(height: AppSizes.spacing),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spacing),
            child: LabeledAmount(
              label: AppStrings.closingBalance,
              value: formatRupiah(month.closingBalance),
              valueStyle: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ],
    );
  }
}
