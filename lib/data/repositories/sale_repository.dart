import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/tables.dart';
import 'stock_adjuster.dart';
import 'transaction_repository.dart';

/// Pintu akses data penjualan. Layar hanya boleh memakai kelas ini untuk penjualan.
///
/// Setiap fungsi mengubah stok dan transaksi dalam SATU paket (`transaction`).
/// Kalau ada yang gagal (misalnya stok kurang), semua perubahan dibatalkan.
///
/// Aturan yang dijaga di sini:
/// - Stok tidak boleh minus.
/// - Mengubah atau menghapus penjualan mengembalikan stok lebih dulu.
class SaleRepository {
  final AppDatabase _database;
  final StockAdjuster _stock;

  SaleRepository(this._database) : _stock = StockAdjuster(_database);

  /// Menyimpan penjualan baru, mengurangi stok, dan mengembalikan id transaksi.
  ///
  /// Melempar `InsufficientStockException` kalau stok tidak cukup.
  Future<int> addSale({
    required DateTime date,
    required OrderType orderType,
    required List<NewTransactionItem> items,
  }) async {
    _checkItems(items);
    return _database.transaction(() async {
      await _decreaseStock(items);

      final transactionId = await _database
          .into(_database.cashTransactions)
          .insert(
            CashTransactionsCompanion.insert(
              type: TransactionType.sale,
              date: date,
              amount: _totalOf(items),
              orderType: Value(orderType),
            ),
          );
      await _insertItems(transactionId, items);
      return transactionId;
    });
  }

  /// Mengganti tanggal, jenis pesanan, dan rincian penjualan yang sudah ada.
  ///
  /// Caranya: stok lama dikembalikan dulu, lalu stok baru dikurangi.
  /// Melempar `InsufficientStockException` kalau stok tidak cukup.
  Future<void> updateSale({
    required int id,
    required DateTime date,
    required OrderType orderType,
    required List<NewTransactionItem> items,
  }) async {
    _checkItems(items);
    return _database.transaction(() async {
      await _requireSale(id);
      await _restoreStock(id);
      await (_database.delete(
        _database.transactionItems,
      )..where((table) => table.transactionId.equals(id))).go();

      await _decreaseStock(items);
      await (_database.update(
        _database.cashTransactions,
      )..where((table) => table.id.equals(id))).write(
        CashTransactionsCompanion(
          date: Value(date),
          amount: Value(_totalOf(items)),
          orderType: Value(orderType),
        ),
      );
      await _insertItems(id, items);
    });
  }

  /// Menghapus penjualan dan mengembalikan stoknya.
  Future<void> deleteSale(int id) {
    return _database.transaction(() async {
      await _requireSale(id);
      await _restoreStock(id);
      await (_database.delete(
        _database.cashTransactions,
      )..where((table) => table.id.equals(id))).go();
    });
  }

  /// Memeriksa daftar produk yang akan dijual. Ini kesalahan program,
  /// bukan kesalahan pengguna (layar sudah memeriksanya lebih dulu).
  void _checkItems(List<NewTransactionItem> items) {
    if (items.isEmpty) {
      throw ArgumentError('Penjualan harus punya minimal satu produk.');
    }
    for (final item in items) {
      if (item.quantity <= 0 || item.unitPrice <= 0) {
        throw ArgumentError('Jumlah dan harga harus lebih dari 0.');
      }
    }
  }

  /// Total uang penjualan = jumlah x harga satuan, dijumlahkan semua baris.
  int _totalOf(List<NewTransactionItem> items) {
    var total = 0;
    for (final item in items) {
      total += item.quantity * item.unitPrice;
    }
    return total;
  }

  /// Memastikan transaksi dengan id ini ada dan berjenis penjualan.
  Future<void> _requireSale(int id) async {
    final row = await (_database.select(
      _database.cashTransactions,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (row == null || row.type != TransactionType.sale) {
      throw StateError('Transaksi $id bukan penjualan yang tersimpan.');
    }
  }

  /// Menyimpan baris rincian untuk satu transaksi.
  Future<void> _insertItems(
    int transactionId,
    List<NewTransactionItem> items,
  ) async {
    for (final item in items) {
      await _database
          .into(_database.transactionItems)
          .insert(
            TransactionItemsCompanion.insert(
              transactionId: transactionId,
              productId: item.productId,
              quantity: item.quantity,
              unitPrice: item.unitPrice,
            ),
          );
    }
  }

  /// Mengurangi stok semua produk yang dijual.
  ///
  /// Jumlah dijumlahkan per produk lebih dulu. Jadi kalau produk yang sama
  /// muncul dua kali, stoknya tetap diperiksa terhadap jumlah gabungan.
  Future<void> _decreaseStock(List<NewTransactionItem> items) async {
    final quantityByProduct = <int, int>{};
    for (final item in items) {
      quantityByProduct[item.productId] =
          (quantityByProduct[item.productId] ?? 0) + item.quantity;
    }

    for (final entry in quantityByProduct.entries) {
      await _stock.decrease(entry.key, entry.value);
    }
  }

  /// Mengembalikan stok dari semua rincian milik satu penjualan.
  Future<void> _restoreStock(int transactionId) async {
    final items = await (_database.select(
      _database.transactionItems,
    )..where((table) => table.transactionId.equals(transactionId))).get();

    for (final item in items) {
      await _stock.increase(item.productId, item.quantity);
    }
  }
}
