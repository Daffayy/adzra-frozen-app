import '../calculators/balance_calculator.dart';
import '../models/ledger_models.dart';
import '../repositories/period_balance_repository.dart';
import '../repositories/transaction_repository.dart';

/// Menyusun isi Buku Kas satu bulan dari data di repository.
///
/// Layar memakai kelas ini, bukan repository, untuk membaca Buku Kas.
class CashBookService {
  final TransactionRepository transactionRepository;
  final PeriodBalanceRepository periodBalanceRepository;

  CashBookService({
    required this.transactionRepository,
    required this.periodBalanceRepository,
  });

  /// Menyimpan saldo awal yang diisi owner untuk satu bulan.
  Future<void> setOpeningBalance({
    required int year,
    required int month,
    required int openingBalance,
  }) {
    return periodBalanceRepository.setOpeningBalance(
      year: year,
      month: month,
      openingBalance: openingBalance,
    );
  }

  /// Mengambil Buku Kas lengkap untuk satu bulan.
  Future<CashBookMonth> getMonth({
    required int year,
    required int month,
  }) async {
    final storedBalance = await periodBalanceRepository.getOpeningBalance(
      year: year,
      month: month,
    );
    final openingBalance =
        storedBalance ?? await _carryOverOpeningBalance(year, month);

    final monthTransactions = await transactionRepository
        .getTransactionsInMonth(year: year, month: month);

    return CashBookMonth(
      openingBalance: openingBalance,
      isOpeningBalanceSet: storedBalance != null,
      rows: BalanceCalculator.buildLedgerRows(
        openingBalance: openingBalance,
        transactions: monthTransactions,
      ),
      totalMoneyIn: BalanceCalculator.totalMoneyIn(monthTransactions),
      totalMoneyOut: BalanceCalculator.totalMoneyOut(monthTransactions),
      closingBalance: BalanceCalculator.closingBalance(
        openingBalance: openingBalance,
        transactions: monthTransactions,
      ),
    );
  }

  /// Menghitung saldo awal otomatis untuk bulan yang belum diisi owner.
  ///
  /// Caranya: cari bulan terakhir sebelumnya yang saldo awalnya sudah diisi,
  /// lalu hitung maju bulan demi bulan sampai tepat sebelum bulan yang diminta.
  /// Kalau tidak ada bulan sebelumnya yang diisi, saldo awalnya 0.
  Future<int> _carryOverOpeningBalance(int year, int month) async {
    final lastSet = await periodBalanceRepository.getLatestBefore(
      year: year,
      month: month,
    );
    if (lastSet == null) {
      return 0;
    }

    var balance = lastSet.openingBalance;
    var currentMonth = DateTime(lastSet.year, lastSet.month);
    final targetMonth = DateTime(year, month);

    while (currentMonth.isBefore(targetMonth)) {
      final monthTransactions = await transactionRepository
          .getTransactionsInMonth(
            year: currentMonth.year,
            month: currentMonth.month,
          );
      balance = BalanceCalculator.closingBalance(
        openingBalance: balance,
        transactions: monthTransactions,
      );
      currentMonth = DateTime(currentMonth.year, currentMonth.month + 1);
    }
    return balance;
  }
}
