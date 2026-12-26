import 'package:flutter/widgets.dart';

import '../../../core/validators.dart';
import '../../../data/database/app_database.dart';

/// Satu baris produk di form penjualan yang sedang diisi (belum disimpan).
///
/// Menyimpan produknya dan dua kolom isian: jumlah dan harga satuan.
class SaleLineDraft {
  /// Produk yang dijual di baris ini.
  final Product product;

  /// Isian jumlah.
  final TextEditingController quantityController;

  /// Isian harga satuan.
  final TextEditingController priceController;

  /// Membuat baris baru. Kalau [unitPrice] kosong, dipakai harga jual produk.
  SaleLineDraft({required this.product, int quantity = 1, int? unitPrice})
    : quantityController = TextEditingController(text: '$quantity'),
      priceController = TextEditingController(
        text: '${unitPrice ?? product.sellPrice}',
      );

  /// Jumlah yang diisi. `null` kalau kosong atau 0.
  int? get quantity => parseAmount(quantityController.text);

  /// Harga satuan yang diisi. `null` kalau kosong atau 0.
  int? get unitPrice => parseAmount(priceController.text);

  /// True kalau jumlah dan harga sudah terisi dengan benar.
  bool get isValid => quantity != null && unitPrice != null;

  /// Jumlah x harga satuan. 0 kalau isiannya belum benar.
  int get subtotal => isValid ? quantity! * unitPrice! : 0;

  /// Membuang pengendali teks. Wajib dipanggil saat baris tidak dipakai lagi.
  void dispose() {
    quantityController.dispose();
    priceController.dispose();
  }
}

/// Total uang dari semua baris produk.
int totalOfLines(List<SaleLineDraft> lines) {
  var total = 0;
  for (final line in lines) {
    total += line.subtotal;
  }
  return total;
}
