import 'ledger_models.dart';
import 'report_models.dart';

/// Isi Buku Kas untuk satu periode laporan, siap diekspor ke PDF atau Excel.
class ExportLedger {
  /// Periode yang diekspor.
  final ReportPeriod period;

  /// Saldo tepat sebelum hari pertama periode (saldo awal periode).
  final int openingBalance;

  /// Baris Buku Kas selama periode, dengan saldo berjalan.
  final List<LedgerRow> rows;

  /// Total uang masuk selama periode.
  final int totalMoneyIn;

  /// Total uang keluar selama periode.
  final int totalMoneyOut;

  /// Saldo setelah transaksi terakhir periode (sama dengan saldo awal kalau kosong).
  final int closingBalance;

  const ExportLedger({
    required this.period,
    required this.openingBalance,
    required this.rows,
    required this.totalMoneyIn,
    required this.totalMoneyOut,
    required this.closingBalance,
  });
}
