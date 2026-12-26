import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/tables.dart';
import '../models/transaction_line.dart';

/// Satu baris rincian produk yang akan disimpan bersama transaksi.
class NewTransactionItem {
  final int productId;
  final int quantity;
  final int unitPrice;

  const NewTransactionItem({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
  });
}

/// Pintu akses data transaksi kas. Layar hanya boleh memakai kelas ini.
///
/// Kelas ini hanya menyimpan dan membaca data. Mengubah dan menghapus transaksi
/// dilakukan lewat `SaleRepository` (penjualan) dan `CashEntryRepository`
/// (uang keluar dan tambah modal), karena keduanya ikut mengatur stok.
class TransactionRepository {
  final AppDatabase _database;

  TransactionRepository(this._database);

  /// Menyimpan transaksi beserta rinciannya dan mengembalikan id transaksi.
  ///
  /// Transaksi dan rinciannya disimpan dalam satu paket (`transaction`),
  /// jadi kalau salah satu gagal, semuanya dibatalkan.
  Future<int> addTransaction({
    required TransactionType type,
    required DateTime date,
    required int amount,
    String note = '',
    OrderType? orderType,
    List<NewTransactionItem> items = const [],
  }) {
    return _database.transaction(() async {
      final transactionId = await _database
          .into(_database.cashTransactions)
          .insert(
            CashTransactionsCompanion.insert(
              type: type,
              date: date,
              amount: amount,
              note: Value(note),
              orderType: Value(orderType),
            ),
          );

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
      return transactionId;
    });
  }

  /// Mengambil semua transaksi, urut dari tanggal paling lama.
  /// Transaksi dengan tanggal sama diurutkan menurut waktu dicatat.
  Future<List<CashTransaction>> getAllTransactions() {
    final query = _database.select(_database.cashTransactions)
      ..orderBy([
        (table) => OrderingTerm.asc(table.date),
        (table) => OrderingTerm.asc(table.id),
      ]);
    return query.get();
  }

  /// Mengambil keterangan yang pernah dipakai untuk jenis transaksi tertentu.
  ///
  /// Hasilnya tanpa duplikat, dengan yang paling baru dipakai di urutan pertama.
  /// Dipakai untuk saran otomatis saat mengetik keterangan.
  Future<List<String>> getRecentNotes(TransactionType type) async {
    final query = _database.select(_database.cashTransactions)
      ..where(
        (table) => table.type.equalsValue(type) & table.note.equals('').not(),
      )
      ..orderBy([(table) => OrderingTerm.desc(table.id)])
      ..limit(200);
    final rows = await query.get();

    // Duplikat dibuang di sini (bukan di database) supaya "Listrik" dan
    // "listrik" dianggap sama. Yang dipertahankan adalah penulisan terbaru.
    final seen = <String>{};
    final notes = <String>[];
    for (final row in rows) {
      if (seen.add(row.note.toLowerCase())) {
        notes.add(row.note);
      }
    }
    return notes;
  }

  /// Mengambil transaksi dalam satu bulan, urut dari tanggal paling lama.
  Future<List<CashTransaction>> getTransactionsInMonth({
    required int year,
    required int month,
  }) {
    // `DateTime(year, month + 1)` otomatis pindah ke tahun berikutnya bila month = 12.
    final start = DateTime(year, month);
    final end = DateTime(year, month + 1);

    final query = _database.select(_database.cashTransactions)
      ..where(
        (table) =>
            table.date.isBiggerOrEqualValue(start) &
            table.date.isSmallerThanValue(end),
      )
      ..orderBy([
        (table) => OrderingTerm.asc(table.date),
        (table) => OrderingTerm.asc(table.id),
      ]);
    return query.get();
  }

  /// Mengambil rincian produk milik satu transaksi.
  Future<List<TransactionItem>> getItemsOfTransaction(int transactionId) {
    final query = _database.select(_database.transactionItems)
      ..where((table) => table.transactionId.equals(transactionId));
    return query.get();
  }

  /// Mengambil transaksi dari tanggal [start] sampai sebelum [endExclusive],
  /// urut dari tanggal paling lama.
  Future<List<CashTransaction>> getTransactionsBetween({
    required DateTime start,
    required DateTime endExclusive,
  }) {
    final query = _database.select(_database.cashTransactions)
      ..where(
        (table) =>
            table.date.isBiggerOrEqualValue(start) &
            table.date.isSmallerThanValue(endExclusive),
      )
      ..orderBy([
        (table) => OrderingTerm.asc(table.date),
        (table) => OrderingTerm.asc(table.id),
      ]);
    return query.get();
  }

  /// Mengambil rincian produk satu transaksi beserta data produknya,
  /// urut sesuai waktu dicatat.
  Future<List<TransactionLine>> getLinesOfTransaction(int transactionId) async {
    final items = _database.transactionItems;
    final products = _database.products;

    final query =
        _database.select(items).join([
            innerJoin(products, products.id.equalsExp(items.productId)),
          ])
          ..where(items.transactionId.equals(transactionId))
          ..orderBy([OrderingTerm.asc(items.id)]);

    final rows = await query.get();
    return [
      for (final row in rows)
        TransactionLine(
          item: row.readTable(items),
          product: row.readTable(products),
        ),
    ];
  }
}
