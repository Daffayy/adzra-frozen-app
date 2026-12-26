import '../database/app_database.dart';

/// Satu baris di Buku Kas: satu transaksi beserta saldo setelah transaksi itu.
class LedgerRow {
  /// Transaksi yang ditampilkan di baris ini.
  final CashTransaction transaction;

  /// Uang masuk di baris ini (0 kalau transaksinya uang keluar).
  final int moneyIn;

  /// Uang keluar di baris ini (0 kalau transaksinya uang masuk).
  final int moneyOut;

  /// Saldo setelah transaksi ini.
  final int balance;

  const LedgerRow({
    required this.transaction,
    required this.moneyIn,
    required this.moneyOut,
    required this.balance,
  });
}

/// Seluruh isi Buku Kas untuk satu bulan.
class CashBookMonth {
  /// Saldo awal bulan ini.
  final int openingBalance;

  /// True kalau owner sudah mengisi saldo awal sendiri.
  /// False kalau nilainya terisi otomatis dari saldo akhir bulan lalu.
  final bool isOpeningBalanceSet;

  /// Baris-baris Buku Kas, urut dari tanggal paling lama.
  final List<LedgerRow> rows;

  /// Total uang masuk selama bulan ini.
  final int totalMoneyIn;

  /// Total uang keluar selama bulan ini.
  final int totalMoneyOut;

  /// Saldo akhir bulan ini.
  final int closingBalance;

  const CashBookMonth({
    required this.openingBalance,
    required this.isOpeningBalanceSet,
    required this.rows,
    required this.totalMoneyIn,
    required this.totalMoneyOut,
    required this.closingBalance,
  });
}
