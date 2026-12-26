import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/date_field.dart';
import '../../../core/widgets/labeled_amount.dart';
import '../../../data/database/tables.dart';
import 'order_type_selector.dart';
import 'sale_line_card.dart';
import 'sale_line_draft.dart';

/// Isi form penjualan: tanggal, daftar produk, total, pesan error, dan tombol.
///
/// Widget ini hanya menampilkan. Semua aksi dikirim lewat callback ke layar.
class SaleFormBody extends StatelessWidget {
  final DateTime date;

  /// Jenis pesanan yang sedang dipilih.
  final OrderType orderType;
  final List<SaleLineDraft> lines;

  /// Pesan kesalahan di atas tombol Simpan. `null` berarti tidak ada.
  final String? errorMessage;

  /// True kalau sedang mengubah penjualan lama (tombol Hapus ditampilkan).
  final bool isEditing;

  final VoidCallback onPickDate;
  final void Function(OrderType orderType) onOrderTypeChanged;
  final VoidCallback onLineChanged;
  final void Function(SaleLineDraft line) onRemoveLine;
  final VoidCallback onAddProduct;
  final VoidCallback onSave;
  final VoidCallback onDelete;

  const SaleFormBody({
    super.key,
    required this.date,
    required this.orderType,
    required this.lines,
    required this.errorMessage,
    required this.isEditing,
    required this.onPickDate,
    required this.onOrderTypeChanged,
    required this.onLineChanged,
    required this.onRemoveLine,
    required this.onAddProduct,
    required this.onSave,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSizes.spacing),
      children: [
        DateField(date: date, onTap: onPickDate),
        const SizedBox(height: AppSizes.spacing),
        OrderTypeSelector(selected: orderType, onSelected: onOrderTypeChanged),
        const SizedBox(height: AppSizes.spacing),
        for (final line in lines)
          SaleLineCard(
            key: ObjectKey(line),
            line: line,
            onChanged: onLineChanged,
            onRemove: () => onRemoveLine(line),
          ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
          ),
          onPressed: onAddProduct,
          icon: const Icon(Icons.add),
          label: const Text(AppStrings.addSaleProduct),
        ),
        const SizedBox(height: AppSizes.spacing),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spacing),
            child: LabeledAmount(
              label: AppStrings.saleTotal,
              value: formatRupiah(totalOfLines(lines)),
              valueStyle: const TextStyle(
                fontSize: AppSizes.balanceFont,
                fontWeight: FontWeight.bold,
                color: AppColors.income,
              ),
            ),
          ),
        ),
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSizes.spacing),
            child: Text(
              errorMessage!,
              style: const TextStyle(
                color: AppColors.expense,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        const SizedBox(height: AppSizes.spacing),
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
