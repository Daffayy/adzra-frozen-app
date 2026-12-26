import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/form_text_field.dart';
import 'sale_line_draft.dart';

/// Kartu satu produk di form penjualan: nama, jumlah, harga, dan subtotal.
class SaleLineCard extends StatelessWidget {
  final SaleLineDraft line;

  /// Dipanggil setiap kali jumlah atau harga berubah (untuk menghitung ulang total).
  final VoidCallback onChanged;

  /// Dipanggil saat tombol keluarkan produk ditekan.
  final VoidCallback onRemove;

  const SaleLineCard({
    super.key,
    required this.line,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final product = line.product;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  iconSize: AppSizes.iconButton,
                  tooltip: AppStrings.removeLine,
                  color: AppColors.expense,
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text('${AppStrings.stockText}: ${product.stock} ${product.unit}'),
            const SizedBox(height: AppSizes.spacing),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: FormTextField(
                    controller: line.quantityController,
                    label: AppStrings.saleQuantityLabel,
                    errorText: null,
                    maxLength: 9,
                    isNumber: true,
                    onChanged: onChanged,
                  ),
                ),
                const SizedBox(width: AppSizes.spacing),
                Expanded(
                  child: FormTextField(
                    controller: line.priceController,
                    label: AppStrings.saleUnitPriceLabel,
                    errorText: null,
                    maxLength: 12,
                    isNumber: true,
                    prefixText: 'Rp ',
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
            Text(
              '${AppStrings.saleSubtotal}: ${formatRupiah(line.subtotal)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
