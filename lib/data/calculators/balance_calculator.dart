import '../database/app_database.dart';
import '../database/tables.dart';
import '../models/ledger_models.dart';

/// Satu-satunya tempat perhitungan saldo di aplikasi.
///
/// Saldo tidak disimpan di database. Saldo selalu dihitung ulang dari
/// saldo awal ditambah uang masuk dikurangi uang keluar, jadi mengubah atau
/// menghapus transaksi lama tidak membuat saldo salah.
///
/// Daftar transaksi yang diberikan harus sudah berurutan dari yang paling lama.
class BalanceCalculator {
  const BalanceCalculator._();

  /// True kalau jenis transaksi ini menambah uang (penjualan dan tambah modal).
  static bool isMoneyIn(TransactionType type) {
    return type == TransactionType.sale || type == TransactionType.capital;
  }

  /// Jumlah uang dari semua transaksi uang masuk.
  static int totalMoneyIn(List<CashTransaction> transactions) {
    var total = 0;
    for (final transaction in transactions) {
      if (isMoneyIn(transaction.type)) {
        total += transaction.amount;
      }
    }
    return total;
  }

  /// Jumlah uang dari semua transaksi uang keluar.
  static int totalMoneyOut(List<CashTransaction> transactions) {
    var total = 0;
    for (final transaction in transactions) {
      if (!isMoneyIn(transaction.type)) {
        total += transaction.amount;
      }
    }
    return total;
  }

  /// Saldo akhir = saldo awal + uang masuk - uang keluar.
  static int closingBalance({
    required int openingBalance,
    required List<CashTransaction> transactions,
  }) {
    return openingBalance +
        totalMoneyIn(transactions) -
        totalMoneyOut(transactions);
  }

  /// Membuat baris Buku Kas lengkap dengan saldo berjalan.
  static List<LedgerRow> buildLedgerRows({
    required int openingBalance,
    required List<CashTransaction> transactions,
  }) {
    final rows = <LedgerRow>[];
    var runningBalance = openingBalance;

    for (final transaction in transactions) {
      final isIn = isMoneyIn(transaction.type);
      runningBalance += isIn ? transaction.amount : -transaction.amount;

      rows.add(
        LedgerRow(
          transaction: transaction,
          moneyIn: isIn ? transaction.amount : 0,
          moneyOut: isIn ? 0 : transaction.amount,
          balance: runningBalance,
        ),
      );
    }
    return rows;
  }
}
