import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../data/database/app_database.dart';
import '../providers/product_providers.dart';
import '../widgets/product_tile.dart';
import 'product_form_screen.dart';

/// Layar daftar produk beserta stoknya.
class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key});

  /// Membuka form produk. Kalau [product] kosong, form untuk produk baru.
  void _openForm(BuildContext context, {Product? product}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductFormScreen(existing: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.productListTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.spacing),
            child: ElevatedButton.icon(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text(AppStrings.addProduct),
            ),
          ),
          Expanded(
            child: products.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(child: Text(AppStrings.loadError)),
              data: (list) {
                if (list.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSizes.spacing),
                      child: Text(
                        AppStrings.emptyProducts,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) => ProductTile(
                    product: list[index],
                    onTap: () => _openForm(context, product: list[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
