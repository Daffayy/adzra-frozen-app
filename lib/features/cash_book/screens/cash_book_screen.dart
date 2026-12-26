import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_strings.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/period_selector.dart';
import '../../../data/database/tables.dart';
import '../../../data/models/ledger_models.dart';
import '../../../data/providers/data_providers.dart';
import '../../record/screens/transaction_form_screen.dart';
import '../../sale/screens/sale_form_screen.dart';
import '../providers/cash_book_providers.dart';
import '../providers/refresh_money_data.dart';
import '../widgets/cash_book_content.dart';
import '../widgets/edit_opening_balance_dialog.dart';

/// Layar Buku Kas: isi kas satu bulan, mirip buku tulis.
class CashBookScreen extends ConsumerWidget {
  const CashBookScreen({super.key});

  /// Menampilkan dialog ubah saldo awal, lalu menyimpan hasilnya.
  Future<void> _editOpeningBalance(
    BuildContext context,
    WidgetRef ref,
    DateTime month,
    CashBookMonth data,
  ) async {
    final newBalance = await showDialog<int>(
      context: context,
      builder: (_) =>
          EditOpeningBalanceDialog(currentBalance: data.openingBalance),
    );
    if (newBalance == null) {
      return;
    }

    try {
      await ref
          .read(cashBookServiceProvider)
          .setOpeningBalance(
            year: month.year,
            month: month.month,
            openingBalance: newBalance,
          );
      // Saldo bulan-bulan berikutnya ikut berubah, jadi semua dimuat ulang.
      refreshMoneyData(ref);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text(AppStrings.saveError)));
      }
    }
  }

  /// Membuka form ubah untuk transaksi pada baris yang ditekan.
  /// Penjualan punya form sendiri karena ada rincian produk dan stok.
  void _openRow(BuildContext context, LedgerRow row) {
    final transaction = row.transaction;
    final Widget form = transaction.type == TransactionType.sale
        ? SaleFormScreen(existing: transaction)
        : TransactionFormScreen(type: transaction.type, existing: transaction);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => form));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final monthData = ref.watch(cashBookMonthProvider(month));

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.cashBookTitle)),
      body: Column(
        children: [
          PeriodSelector(
            label: formatMonthYear(month),
            previousTooltip: AppStrings.previousMonth,
            nextTooltip: AppStrings.nextMonth,
            onPrevious: ref
                .read(selectedMonthProvider.notifier)
                .goToPreviousMonth,
            onNext: ref.read(selectedMonthProvider.notifier).goToNextMonth,
          ),
          Expanded(
            child: monthData.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(child: Text(AppStrings.loadError)),
              data: (data) => CashBookContent(
                month: data,
                onEditOpeningBalance: () =>
                    _editOpeningBalance(context, ref, month, data),
                onRowTap: (row) => _openRow(context, row),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
