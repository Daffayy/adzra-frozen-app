import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Pintu akses data produk. Layar hanya boleh memakai kelas ini, bukan database.
class ProductRepository {
  final AppDatabase _database;

  ProductRepository(this._database);

  /// Menyimpan produk baru dan mengembalikan id-nya.
  Future<int> addProduct({
    required String name,
    required String unit,
    required int sellPrice,
    int stock = 0,
  }) {
    return _database
        .into(_database.products)
        .insert(
          ProductsCompanion.insert(
            name: name,
            unit: unit,
            sellPrice: sellPrice,
            stock: Value(stock),
          ),
        );
  }

  /// Mengubah data satu produk, termasuk koreksi jumlah stok.
  Future<void> updateProduct({
    required int id,
    required String name,
    required String unit,
    required int sellPrice,
    required int stock,
  }) {
    final query = _database.update(_database.products)
      ..where((table) => table.id.equals(id));
    return query.write(
      ProductsCompanion(
        name: Value(name),
        unit: Value(unit),
        sellPrice: Value(sellPrice),
        stock: Value(stock),
      ),
    );
  }

  /// Mengaktifkan atau menonaktifkan produk.
  ///
  /// Produk tidak pernah dihapus supaya riwayat transaksinya tetap utuh.
  Future<void> setProductActive({required int id, required bool isActive}) {
    final query = _database.update(_database.products)
      ..where((table) => table.id.equals(id));
    return query.write(ProductsCompanion(isActive: Value(isActive)));
  }

  /// Mengambil semua produk (aktif dan nonaktif), diurutkan menurut nama.
  Future<List<Product>> getAllProducts() {
    final query = _database.select(_database.products)
      ..orderBy([(table) => OrderingTerm.asc(table.name)]);
    return query.get();
  }
}
