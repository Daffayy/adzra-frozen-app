import 'package:flutter/widgets.dart';

import '../../../core/validators.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/cash_entry_repository.dart';

/// Isian pembelian stok di form uang keluar yang sedang diisi (belum disimpan).
///
/// Menyimpan produk yang dipilih dan kolom jumlah barang. Kalau tidak ada
/// produk yang dipilih, uang keluar dicatat tanpa mengubah stok.
class StockPurchaseDraft {
  /// Produk yang dipilih. `null` berarti tidak ada pembelian stok.
  Product? product;

  /// Isian jumlah barang yang dibeli.
  final TextEditingController quantityController = TextEditingController();

  /// True kalau owner sudah memilih produk.
  bool get isChosen => product != null;

  /// Jumlah yang diisi. `null` kalau kosong atau 0.
  int? get quantity => parseAmount(quantityController.text);

  /// Memilih produk. Jumlah awalnya 1 kalau belum diisi.
  void choose(Product chosen, {int? initialQuantity}) {
    product = chosen;
    if (initialQuantity != null) {
      quantityController.text = '$initialQuantity';
    } else if (quantityController.text.isEmpty) {
      quantityController.text = '1';
    }
  }

  /// Membatalkan pilihan produk.
  void clear() {
    product = null;
    quantityController.clear();
  }

  /// Hasil akhir untuk repository. `null` kalau tidak ada pembelian stok.
  /// Hanya boleh dipanggil setelah isiannya diperiksa (jumlah sudah benar).
  StockPurchase? toPurchase() {
    final chosen = product;
    final amount = quantity;
    if (chosen == null || amount == null) {
      return null;
    }
    return StockPurchase(productId: chosen.id, quantity: amount);
  }

  /// Membuang pengendali teks. Wajib dipanggil saat form ditutup.
  void dispose() {
    quantityController.dispose();
  }
}
