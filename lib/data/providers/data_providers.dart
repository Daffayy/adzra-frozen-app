import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';
import '../database/database_location.dart';
import '../exporters/file_sharer.dart';
import '../repositories/cash_entry_repository.dart';
import '../repositories/period_balance_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/sale_repository.dart';
import '../repositories/transaction_repository.dart';
import '../services/backup_file_picker.dart';
import '../services/backup_service.dart';
import '../services/cash_book_service.dart';
import '../services/report_exporter.dart';
import '../services/report_service.dart';

/// Database aplikasi. Hanya dibuat satu kali dan ditutup otomatis saat aplikasi berhenti.
final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.persistent();
  ref.onDispose(database.close);
  return database;
});

/// Repository produk.
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(databaseProvider));
});

/// Repository transaksi kas.
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(databaseProvider));
});

/// Repository penjualan (menjaga stok tetap benar).
final saleRepositoryProvider = Provider<SaleRepository>((ref) {
  return SaleRepository(ref.watch(databaseProvider));
});

/// Repository uang keluar dan tambah modal (termasuk pembelian stok).
final cashEntryRepositoryProvider = Provider<CashEntryRepository>((ref) {
  return CashEntryRepository(ref.watch(databaseProvider));
});

/// Repository saldo awal per bulan.
final periodBalanceRepositoryProvider = Provider<PeriodBalanceRepository>((
  ref,
) {
  return PeriodBalanceRepository(ref.watch(databaseProvider));
});

/// Service yang menyusun isi Buku Kas satu bulan.
final cashBookServiceProvider = Provider<CashBookService>((ref) {
  return CashBookService(
    transactionRepository: ref.watch(transactionRepositoryProvider),
    periodBalanceRepository: ref.watch(periodBalanceRepositoryProvider),
  );
});

/// Service yang menyusun laporan harian, mingguan, dan bulanan.
final reportServiceProvider = Provider<ReportService>((ref) {
  return ReportService(
    transactionRepository: ref.watch(transactionRepositoryProvider),
    cashBookService: ref.watch(cashBookServiceProvider),
  );
});

/// Pengirim file ke aplikasi lain. Test mengganti ini dengan pengirim tiruan.
final fileSharerProvider = Provider<FileSharer>((ref) {
  return SharePlusFileSharer();
});

/// Pembuat dan pengirim file laporan (PDF dan Excel).
final reportExporterProvider = Provider<ReportExporter>((ref) {
  return ReportExporter(
    reportService: ref.watch(reportServiceProvider),
    fileSharer: ref.watch(fileSharerProvider),
  );
});

/// Pemilih file backup. Test mengganti ini dengan pemilih tiruan.
final backupFilePickerProvider = Provider<BackupFilePicker>((ref) {
  return FilePickerBackupFilePicker();
});

/// Pembuat backup dan pemulih data. Dibuat ulang setiap database dibuat ulang.
final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    database: ref.watch(databaseProvider),
    resolveDatabasePath: databaseFilePath,
    resolveTempDirectory: getTemporaryDirectory,
    fileSharer: ref.watch(fileSharerProvider),
  );
});
