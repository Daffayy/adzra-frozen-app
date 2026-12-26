import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/widgets/date_field.dart';
import 'note_field.dart';
import 'stock_purchase_draft.dart';
import 'stock_purchase_section.dart';

/// Isi form uang keluar atau tambah modal: tanggal, jumlah uang, keterangan,
/// bagian beli stok (hanya uang keluar), dan tombol.
///
/// Widget ini hanya menampilkan. Semua aksi dikirim lewat callback ke layar.
class TransactionFormBody extends StatelessWidget {
  final DateTime date;
  final TextEditingController amountController;
  final TextEditingController noteController;

  /// Saran keterangan dari nama yang pernah dipakai.
  final List<String> suggestions;

  /// Isian beli stok. `null` berarti bagian beli stok tidak ditampilkan.
  final StockPurchaseDraft? purchase;

  /// Pesan kesalahan di kolom jumlah uang. `null` berarti tidak ada.
  final String? amountError;

  /// Pesan kesalahan di kolom jumlah barang. `null` berarti tidak ada.
  final String? quantityError;

  /// True kalau sedang mengubah transaksi lama (tombol Hapus ditampilkan).
  final bool isEditing;

  final VoidCallback onPickDate;
  final VoidCallback onAmountChanged;
  final VoidCallback onPickProduct;
  final VoidCallback onClearProduct;
  final VoidCallback onQuantityChanged;
  final VoidCallback onSave;
  final VoidCallback onDelete;

  const TransactionFormBody({
    super.key,
    required this.date,
    required this.amountController,
    required this.noteController,
    required this.suggestions,
    required this.purchase,
    required this.amountError,
    required this.quantityError,
    required this.isEditing,
    required this.onPickDate,
    required this.onAmountChanged,
    required this.onPickProduct,
    required this.onClearProduct,
    required this.onQuantityChanged,
    required this.onSave,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final purchaseDraft = purchase;

    return ListView(
      padding: const EdgeInsets.all(AppSizes.spacing),
      children: [
        DateField(date: date, onTap: onPickDate),
        const SizedBox(height: AppSizes.spacing),
        TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          // Hanya angka yang boleh diketik, maksimal 12 digit.
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(12),
          ],
          decoration: InputDecoration(
            labelText: AppStrings.amountLabel,
            prefixText: 'Rp ',
            border: const OutlineInputBorder(),
            errorText: amountError,
          ),
          onChanged: (_) => onAmountChanged(),
        ),
        const SizedBox(height: AppSizes.spacing),
        NoteField(controller: noteController, suggestions: suggestions),
        const SizedBox(height: AppSizes.spacing),
        if (purchaseDraft != null) ...[
          StockPurchaseSection(
            draft: purchaseDraft,
            quantityError: quantityError,
            onPickProduct: onPickProduct,
            onClear: onClearProduct,
            onChanged: onQuantityChanged,
          ),
          const SizedBox(height: AppSizes.spacing),
        ],
        ElevatedButton(onPressed: onSave, child: const Text(AppStrings.save)),
        if (isEditing) ...[
          const SizedBox(height: AppSizes.spacing),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
              foregroundColor: AppColors.expense,
            ),
            onPressed: onDelete,
            child: const Text(AppStrings.delete),
          ),
        ],
      ],
    );
  }
}
