import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/tables.dart';
import '../models/transaction_line.dart';
import 'stock_adjuster.dart';

/// Pembelian stok yang menyertai satu uang keluar: produk apa dan berapa banyak.
class StockPurchase {
  final int productId;
  final int quantity;

  const StockPurchase({required this.productId, required this.quantity});
}

/// Pintu akses data uang keluar dan tambah modal (transaksi dengan nominal).
/// Layar hanya boleh memakai kelas ini untuk kedua jenis transaksi itu.
///
/// Uang keluar boleh menyertakan [StockPurchase] (pembelian dari supplier),
/// maka stok produk bertambah. Mengubah atau menghapus transaksinya ikut
/// menyesuaikan stok. Semua dilakukan dalam satu paket (`transaction`).
///
/// Penjualan tidak boleh lewat sini, gunakan `SaleRepository`.
class CashEntryRepository {
  final AppDatabase _database;
  final StockAdjuster _stock;

  CashEntryRepository(this._database) : _stock = StockAdjuster(_database);

  /// Menyimpan transaksi baru dan mengembalikan id-nya.
  Future<int> addEntry({
    required TransactionType type,
    required DateTime date,
    required int amount,
    String note = '',
    StockPurchase? purchase,
  }) async {
    _checkInput(type, amount, purchase);
    return _database.transaction(() async {
      final id = await _database
          .into(_database.cashTransactions)
          .insert(
            CashTransactionsCompanion.insert(
              type: type,
              date: date,
              amount: amount,
              note: Value(note),
            ),
          );
      if (purchase != null) {
        await _stock.increase(purchase.productId, purchase.quantity);
        await _insertPurchaseItem(id, amount, purchase);
      }
      return id;
    });
  }

  /// Mengubah tanggal, nominal, keterangan, dan pembelian stok satu transaksi.
  /// Jenis transaksi tidak bisa diubah.
  ///
  /// Melempar `InsufficientStockException` kalau perubahan ini membuat stok
  /// minus (barang dari pembelian ini sudah terlanjur terjual).
  Future<void> updateEntry({
    required int id,
    required DateTime date,
    required int amount,
    required String note,
    StockPurchase? purchase,
  }) async {
    return _database.transaction(() async {
      final entry = await _requireEntry(id);
      _checkInput(entry.type, amount, purchase);

      await _applyStockChange(id, purchase);
      await (_database.delete(
        _database.transactionItems,
      )..where((table) => table.transactionId.equals(id))).go();
      await (_database.update(
        _database.cashTransactions,
      )..where((table) => table.id.equals(id))).write(
        CashTransactionsCompanion(
          date: Value(date),
          amount: Value(amount),
          note: Value(note),
        ),
      );
      if (purchase != null) {
        await _insertPurchaseItem(id, amount, purchase);
      }
    });
  }

  /// Menghapus transaksi. Kalau ada pembelian stok, stoknya dikurangi kembali.
  ///
  /// Melempar `InsufficientStockException` kalau stok sekarang tidak cukup
  /// untuk dikurangi (barangnya sudah terlanjur terjual).
  Future<void> deleteEntry(int id) async {
    return _database.transaction(() async {
      await _requireEntry(id);
      await _applyStockChange(id, null);
      await (_database.delete(
        _database.cashTransactions,
      )..where((table) => table.id.equals(id))).go();
    });
  }

  /// Mengambil pembelian stok milik satu transaksi. Hasilnya `null` kalau
  /// transaksi itu tidak punya pembelian stok.
  Future<TransactionLine?> getPurchaseLine(int transactionId) async {
    final items = _database.transactionItems;
    final products = _database.products;

    final query =
        _database.select(items).join([
            innerJoin(products, products.id.equalsExp(items.productId)),
          ])
          ..where(items.transactionId.equals(transactionId))
          ..limit(1);

    final row = await query.getSingleOrNull();
    if (row == null) {
      return null;
    }
    return TransactionLine(
      item: row.readTable(items),
      product: row.readTable(products),
    );
  }

  /// Memeriksa masukan. Ini kesalahan program, bukan kesalahan pengguna
  /// (layar sudah memeriksanya lebih dulu).
  void _checkInput(TransactionType type, int amount, StockPurchase? purchase) {
    if (type == TransactionType.sale) {
      throw ArgumentError('Penjualan harus lewat SaleRepository.');
    }
    if (amount <= 0) {
      throw ArgumentError('Nominal harus lebih dari 0.');
    }
    if (purchase != null) {
      if (type != TransactionType.expense) {
        throw ArgumentError('Pembelian stok hanya untuk uang keluar.');
      }
      if (purchase.quantity <= 0) {
        throw ArgumentError('Jumlah barang harus lebih dari 0.');
      }
    }
  }

  /// Memastikan transaksi ada dan bukan penjualan, lalu mengembalikannya.
  Future<CashTransaction> _requireEntry(int id) async {
    final row = await (_database.select(
      _database.cashTransactions,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (row == null || row.type == TransactionType.sale) {
      throw StateError('Transaksi $id bukan uang keluar atau tambah modal.');
    }
    return row;
  }

  /// Menyesuaikan stok dari pembelian lama ke pembelian baru ([newPurchase]).
  ///
  /// Yang dihitung adalah SELISIH per produk, bukan "batalkan semua lalu
  /// tambah lagi". Dengan begitu menaikkan jumlah tidak ditolak hanya karena
  /// sebagian barang lama sudah terjual.
  Future<void> _applyStockChange(int id, StockPurchase? newPurchase) async {
    final oldItems = await (_database.select(
      _database.transactionItems,
    )..where((table) => table.transactionId.equals(id))).get();

    // Selisih stok per produk: positif berarti stok naik, negatif berarti turun.
    final changeByProduct = <int, int>{};
    for (final item in oldItems) {
      changeByProduct[item.productId] =
          (changeByProduct[item.productId] ?? 0) - item.quantity;
    }
    if (newPurchase != null) {
      changeByProduct[newPurchase.productId] =
          (changeByProduct[newPurchase.productId] ?? 0) + newPurchase.quantity;
    }

    for (final entry in changeByProduct.entries) {
      if (entry.value > 0) {
        await _stock.increase(entry.key, entry.value);
      } else if (entry.value < 0) {
        await _stock.decrease(entry.key, -entry.value);
      }
    }
  }

  /// Menyimpan rincian pembelian stok.
  ///
  /// Harga satuan adalah nominal dibagi jumlah (dibulatkan ke bawah).
  /// Nilainya hanya catatan, bukan dipakai untuk menghitung saldo.
  Future<void> _insertPurchaseItem(
    int transactionId,
    int amount,
    StockPurchase purchase,
  ) async {
    await _database
        .into(_database.transactionItems)
        .insert(
          TransactionItemsCompanion.insert(
            transactionId: transactionId,
            productId: purchase.productId,
            quantity: purchase.quantity,
            unitPrice: amount ~/ purchase.quantity,
          ),
        );
  }
}
