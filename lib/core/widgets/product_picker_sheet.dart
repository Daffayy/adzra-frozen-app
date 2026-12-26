import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../app_theme.dart';
import '../formatters.dart';
import '../../data/database/app_database.dart';

/// Menampilkan daftar produk untuk dipilih. Hasilnya produk yang dipilih,
/// atau `null` kalau owner menutup daftar tanpa memilih.
///
/// [products] sebaiknya sudah berisi produk aktif yang belum dipilih saja.
Future<Product?> showProductPicker(
  BuildContext context,
  List<Product> products,
) {
  return showModalBottomSheet<Product>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSizes.spacing),
                child: Text(
                  AppStrings.selectProductTitle,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final product in products)
                      ListTile(
                        minTileHeight: AppSizes.buttonHeight + 8,
                        title: Text(product.name),
                        subtitle: Text(
                          '${AppStrings.stockText}: ${product.stock} ${product.unit}',
                        ),
                        trailing: Text(
                          formatRupiah(product.sellPrice),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(product),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
