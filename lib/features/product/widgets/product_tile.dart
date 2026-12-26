import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../data/database/app_database.dart';

/// Satu baris di daftar produk: nama, stok, harga, dan tanda nonaktif.
class ProductTile extends StatelessWidget {
  final Product product;

  /// Dipanggil saat baris ditekan.
  final VoidCallback onTap;

  const ProductTile({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Produk nonaktif ditampilkan dengan warna abu-abu.
    final textColor = product.isActive ? AppColors.text : AppColors.disabled;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacing),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    '${AppStrings.stockText}: ${product.stock} ${product.unit}',
                    style: TextStyle(color: textColor),
                  ),
                  if (!product.isActive)
                    const Text(
                      AppStrings.inactiveLabel,
                      style: TextStyle(color: AppColors.expense),
                    ),
                ],
              ),
            ),
            // Flexible: kalau harga panjang, tulisannya turun ke baris berikutnya.
            Flexible(
              child: Text(
                formatRupiah(product.sellPrice),
                textAlign: TextAlign.end,
                style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
