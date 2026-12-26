import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../data/database/tables.dart';
import '../../sale/screens/sale_form_screen.dart';
import 'transaction_form_screen.dart';

/// Tab Catat: tombol besar untuk memilih jenis catatan.
///
class RecordScreen extends StatelessWidget {
  const RecordScreen({super.key});

  /// Membuka form untuk jenis transaksi yang dipilih.
  void _openForm(BuildContext context, TransactionType type) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormScreen(type: type),
      ),
    );
  }

  /// Membuka form penjualan.
  void _openSaleForm(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SaleFormScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabRecord)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.spacing),
        children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.income,
              foregroundColor: Colors.white,
            ),
            onPressed: () => _openSaleForm(context),
            icon: const Icon(Icons.shopping_cart),
            label: const Text(AppStrings.recordSale),
          ),
          const SizedBox(height: AppSizes.spacing),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.expense,
              foregroundColor: Colors.white,
            ),
            onPressed: () => _openForm(context, TransactionType.expense),
            icon: const Icon(Icons.arrow_upward),
            label: const Text(AppStrings.recordExpense),
          ),
          const SizedBox(height: AppSizes.spacing),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.income,
              foregroundColor: Colors.white,
            ),
            onPressed: () => _openForm(context, TransactionType.capital),
            icon: const Icon(Icons.arrow_downward),
            label: const Text(AppStrings.recordCapital),
          ),
        ],
      ),
    );
  }
}
