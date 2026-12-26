import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/providers/data_providers.dart';

/// Semua produk (aktif dan nonaktif), diurutkan menurut nama.
///
/// Setelah produk ditambah atau diubah, panggil `ref.invalidate(productsProvider)`
/// supaya layar memuat ulang.
final productsProvider = FutureProvider.autoDispose<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).getAllProducts();
});
