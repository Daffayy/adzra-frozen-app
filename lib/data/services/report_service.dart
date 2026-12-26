import '../calculators/balance_calculator.dart';
import '../calculators/report_calculator.dart';
import '../models/export_ledger.dart';
import '../models/report_models.dart';
import '../repositories/transaction_repository.dart';
import 'cash_book_service.dart';

/// Menyusun laporan (harian, mingguan, atau bulanan) dari data yang tersimpan.
class ReportService {
  final TransactionRepository transactionRepository;
  final CashBookService cashBookService;

  ReportService({
    required this.transactionRepository,
    required this.cashBookService,
  });

  /// Mengambil isi laporan untuk satu periode.
  Future<ReportData> getReport(ReportPeriod period) async {
    final transactions = await transactionRepository.getTransactionsBetween(
      start: period.start,
      endExclusive: period.endExclusive,
    );

    return ReportData(
      period: period,
      buckets: ReportCalculator.buildBuckets(
        period: period,
        transactions: transactions,
      ),
      totalMoneyIn: BalanceCalculator.totalMoneyIn(transactions),
      totalMoneyOut: BalanceCalculator.totalMoneyOut(transactions),
      closingBalance: await _balanceAtEndOf(period),
      transactionCount: transactions.length,
    );
  }

  /// Mengambil isi Buku Kas satu periode untuk diekspor.
  ///
  /// Saldo awal periode adalah saldo tepat sebelum hari pertamanya, dihitung
  /// dari saldo awal bulan tempat hari pertama itu berada.
  Future<ExportLedger> getExportLedger(ReportPeriod period) async {
    final transactions = await transactionRepository.getTransactionsBetween(
      start: period.start,
      endExclusive: period.endExclusive,
    );
    final openingBalance = await _balanceBefore(period.start);
    final rows = BalanceCalculator.buildLedgerRows(
      openingBalance: openingBalance,
      transactions: transactions,
    );

    return ExportLedger(
      period: period,
      openingBalance: openingBalance,
      rows: rows,
      totalMoneyIn: BalanceCalculator.totalMoneyIn(transactions),
      totalMoneyOut: BalanceCalculator.totalMoneyOut(transactions),
      closingBalance: rows.isEmpty ? openingBalance : rows.last.balance,
    );
  }

  /// Saldo tepat sebelum [day] dimulai (jam 00:00).
  ///
  /// Dihitung dari saldo awal bulan tempat [day] berada, ditambah semua
  /// transaksi bulan itu yang tanggalnya sebelum [day].
  Future<int> _balanceBefore(DateTime day) async {
    final month = await cashBookService.getMonth(
      year: day.year,
      month: day.month,
    );
    final transactionsBefore = month.rows
        .map((row) => row.transaction)
        .where((transaction) => transaction.date.isBefore(day))
        .toList();

    return BalanceCalculator.closingBalance(
      openingBalance: month.openingBalance,
      transactions: transactionsBefore,
    );
  }

  /// Saldo pada akhir hari terakhir periode.
  ///
  /// Saldo dihitung dari saldo awal bulan tempat hari terakhir itu berada,
  /// ditambah semua transaksi di bulan itu sampai hari terakhir periode.
  /// Dengan begitu minggu yang melewati pergantian bulan tetap benar.
  Future<int> _balanceAtEndOf(ReportPeriod period) async {
    final lastDay = period.lastDay;
    final month = await cashBookService.getMonth(
      year: lastDay.year,
      month: lastDay.month,
    );

    final transactionsUntilEnd = month.rows
        .map((row) => row.transaction)
        .where((transaction) => transaction.date.isBefore(period.endExclusive))
        .toList();

    return BalanceCalculator.closingBalance(
      openingBalance: month.openingBalance,
      transactions: transactionsUntilEnd,
    );
  }
}
