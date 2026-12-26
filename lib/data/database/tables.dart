import 'package:drift/drift.dart';

/// Jenis transaksi kas.
///
/// PENTING: database menyimpan urutan angkanya (0, 1, 2). Jangan mengubah
/// urutan atau menyisipkan nilai di tengah, tambahkan hanya di paling bawah.
enum TransactionType {
  /// Uang masuk dari penjualan produk.
  sale,

  /// Uang masuk dari tambah modal.
  capital,

  /// Uang keluar (pembelian dari supplier atau biaya lain seperti listrik).
  expense,
}

/// Jenis pesanan sebuah penjualan.
///
/// PENTING: database menyimpan urutan angkanya (0, 1). Jangan mengubah urutan
/// atau menyisipkan nilai di tengah, tambahkan hanya di paling bawah.
enum OrderType {
  /// Pembeli datang langsung ke toko.
  walkIn,

  /// Pesanan diantar ke pembeli (delivery).
  delivery,
}

/// Tabel produk yang dijual.
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Nama produk, contoh: "Nugget Ayam".
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// Satuan produk, contoh: "pcs" atau "pack".
  TextColumn get unit => text().withLength(min: 1, max: 20)();

  /// Harga jual default dalam rupiah.
  IntColumn get sellPrice => integer()();

  /// Jumlah stok saat ini. Tidak boleh minus (dijaga di Task 6).
  IntColumn get stock => integer().withDefault(const Constant(0))();

  /// Produk yang dinonaktifkan tidak tampil di pilihan, tetapi riwayatnya tetap ada.
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

/// Tabel transaksi kas (uang masuk dan uang keluar).
///
/// Nama kelasnya `CashTransaction` supaya tidak tertukar dengan istilah
/// "transaction" milik database.
@DataClassName('CashTransaction')
class CashTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Jenis transaksi (penjualan, tambah modal, atau pengeluaran).
  IntColumn get type => intEnum<TransactionType>()();

  /// Tanggal transaksi.
  DateTimeColumn get date => dateTime()();

  /// Total uang dalam rupiah (selalu positif, arahnya ditentukan oleh `type`).
  IntColumn get amount => integer()();

  /// Keterangan bebas, contoh: "Listrik" atau "NSS".
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Jenis pesanan, hanya diisi untuk penjualan (datang ke toko atau diantar).
  /// Kosong (null) untuk uang keluar, tambah modal, dan penjualan yang dicatat
  /// sebelum fitur ini ada.
  IntColumn get orderType => intEnum<OrderType>().nullable()();
}

/// Tabel rincian produk di dalam satu transaksi.
///
/// Dipakai oleh penjualan (stok berkurang) dan pembelian dari supplier
/// (stok bertambah). Transaksi lain tidak punya rincian.
class TransactionItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Transaksi pemilik rincian ini. Rincian ikut terhapus bila transaksinya dihapus.
  IntColumn get transactionId => integer().references(
    CashTransactions,
    #id,
    onDelete: KeyAction.cascade,
  )();

  IntColumn get productId => integer().references(Products, #id)();

  /// Jumlah barang.
  IntColumn get quantity => integer()();

  /// Harga satuan yang dipakai saat transaksi (bisa beda dari harga default produk).
  IntColumn get unitPrice => integer()();
}

/// Tabel saldo awal per bulan.
class PeriodBalances extends Table {
  /// Tahun periode, contoh: 2026.
  IntColumn get year => integer()();

  /// Bulan periode, 1 sampai 12.
  IntColumn get month => integer()();

  /// Saldo awal bulan tersebut dalam rupiah.
  IntColumn get openingBalance => integer()();

  @override
  Set<Column> get primaryKey => {year, month};
}
