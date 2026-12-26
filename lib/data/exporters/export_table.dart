import '../../core/app_strings.dart';
import '../../core/describe_transaction.dart';
import '../../core/formatters.dart';
import '../models/export_ledger.dart';

/// Satu baris tabel ekspor. Kolom uang yang kosong diisi `null`.
class ExportRow {
  final String date;
  final String description;
  final int? moneyIn;
  final int? moneyOut;
  final int? balance;

  const ExportRow({
    required this.date,
    required this.description,
    this.moneyIn,
    this.moneyOut,
    this.balance,
  });
}

/// Menyusun baris tabel ekspor yang meniru format Buku Kas.
///
/// PDF dan Excel memakai kelas ini, jadi isi keduanya selalu sama.
class ExportTable {
  const ExportTable._();

  /// Judul kolom tabel.
  static const List<String> headers = [
    AppStrings.dateLabel,
    AppStrings.descriptionLabel,
    AppStrings.moneyInLabel,
    AppStrings.moneyOutLabel,
    AppStrings.balanceLabel,
  ];

  /// Baris tabel, berurutan: saldo awal, semua transaksi, total, saldo akhir.
  static List<ExportRow> buildRows(ExportLedger ledger) {
    return [
      ExportRow(
        date: formatDate(ledger.period.start),
        description: AppStrings.openingBalance,
        balance: ledger.openingBalance,
      ),
      for (final row in ledger.rows)
        ExportRow(
          date: formatDate(row.transaction.date),
          description: describeTransaction(row.transaction),
          moneyIn: row.moneyIn > 0 ? row.moneyIn : null,
          moneyOut: row.moneyOut > 0 ? row.moneyOut : null,
          balance: row.balance,
        ),
      ExportRow(
        date: '',
        description: AppStrings.totalLabel,
        moneyIn: ledger.totalMoneyIn,
        moneyOut: ledger.totalMoneyOut,
      ),
      ExportRow(
        date: '',
        description: AppStrings.closingBalance,
        balance: ledger.closingBalance,
      ),
    ];
  }
}
