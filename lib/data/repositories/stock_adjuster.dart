import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Error yang dilempar kalau stok produk tidak cukup untuk dikurangi.
///
/// Terjadi saat menjual produk, atau saat membatalkan pembelian stok yang
/// barangnya sudah terlanjur terjual.
class InsufficientStockException implements Exception {
  /// Nama produk yang stoknya kurang.
  final String productName;

  /// Satuan produk, contoh: "pcs".
  final String unit;

  /// Stok yang tersedia saat ini.
  final int availableStock;

  /// Jumlah yang akan dikurangi.
  final int requestedQuantity;

  const InsufficientStockException({
    required this.productName,
    required this.unit,
    required this.availableStock,
    required this.requestedQuantity,
  });

  @override
  String toString() {
    return 'Stok $productName tidak cukup: tersedia $availableStock, '
        'diminta $requestedQuantity';
  }
}

/// Satu-satunya tempat yang menambah dan mengurangi stok produk.
///
/// PENTING: fungsi di sini harus dipanggil dari dalam `database.transaction`
/// milik pemanggil, supaya perubahan stok dan transaksi dibatalkan bersama
/// kalau ada yang gagal.
class StockAdjuster {
  final AppDatabase _database;

  StockAdjuster(this._database);

  /// Menambah stok satu produk.
  Future<void> increase(int productId, int quantity) async {
    final product = await _getProduct(productId);
    await _writeStock(productId, product.stock + quantity);
  }

  /// Mengurangi stok satu produk.
  ///
  /// Melempar [InsufficientStockException] kalau stok tidak cukup.
  /// Stok tidak pernah dibiarkan minus.
  Future<void> decrease(int productId, int quantity) async {
    final product = await _getProduct(productId);
    if (product.stock < quantity) {
      throw InsufficientStockException(
        productName: product.name,
        unit: product.unit,
        availableStock: product.stock,
        requestedQuantity: quantity,
      );
    }
    await _writeStock(productId, product.stock - quantity);
  }

  /// Mengambil satu produk. Melempar error kalau tidak ditemukan.
  Future<Product> _getProduct(int productId) async {
    final product = await (_database.select(
      _database.products,
    )..where((table) => table.id.equals(productId))).getSingleOrNull();
    if (product == null) {
      throw StateError('Produk $productId tidak ditemukan.');
    }
    return product;
  }

  /// Menulis stok baru untuk satu produk.
  Future<void> _writeStock(int productId, int newStock) {
    return (_database.update(_database.products)
          ..where((table) => table.id.equals(productId)))
        .write(ProductsCompanion(stock: Value(newStock)));
  }
}
