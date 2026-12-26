import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/widgets/form_text_field.dart';
import 'stock_purchase_draft.dart';

/// Bagian form uang keluar untuk pembelian stok dari supplier (boleh dikosongkan).
///
/// Menampilkan tombol pilih produk. Setelah produk dipilih, tampil kartu
/// berisi nama produk dan kolom jumlah barang.
class StockPurchaseSection extends StatelessWidget {
  final StockPurchaseDraft draft;

  /// Pesan kesalahan di kolom jumlah. `null` berarti tidak ada.
  final String? quantityError;

  /// Dipanggil saat tombol Pilih Produk ditekan.
  final VoidCallback onPickProduct;

  /// Dipanggil saat pilihan produk dibatalkan.
  final VoidCallback onClear;

  /// Dipanggil saat isi kolom jumlah berubah.
  final VoidCallback onChanged;

  const StockPurchaseSection({
    super.key,
    required this.draft,
    required this.quantityError,
    required this.onPickProduct,
    required this.onClear,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final product = draft.product;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppStrings.purchaseSectionTitle,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.spacing / 2),
        if (product == null)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
            ),
            onPressed: onPickProduct,
            icon: const Icon(Icons.inventory_2),
            label: const Text(AppStrings.purchasePickProduct),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${product.name} (${AppStrings.stockText}: '
                          '${product.stock} ${product.unit})',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        iconSize: AppSizes.iconButton,
                        tooltip: AppStrings.purchaseRemoveProduct,
                        color: AppColors.expense,
                        onPressed: onClear,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.spacing),
                  FormTextField(
                    controller: draft.quantityController,
                    label: AppStrings.purchaseQuantityLabel,
                    errorText: quantityError,
                    maxLength: 9,
                    isNumber: true,
                    onChanged: onChanged,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
