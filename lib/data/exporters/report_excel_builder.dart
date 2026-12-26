import 'package:excel/excel.dart';

import '../../core/app_strings.dart';
import '../../core/report_period_label.dart';
import '../models/export_ledger.dart';
import 'export_table.dart';

/// Membuat file Excel (.xlsx) Buku Kas untuk satu periode.
///
/// Kolom uang diisi angka (bukan teks) supaya owner bisa menghitung ulang di Excel.
class ReportExcelBuilder {
  const ReportExcelBuilder._();

  /// Nama lembar kerja di dalam file Excel.
  static const String sheetName = AppStrings.cashBookTitle;

  /// Baris ke berapa (mulai dari 0) judul kolom tabel berada.
  static const int headerRowIndex = 3;

  /// Membuat isi file Excel.
  static List<int> build(ExportLedger ledger) {
    final excel = Excel.createExcel();
    // Lembar bawaan bernama "Sheet1" diganti namanya, bukan dibuat dua.
    excel.rename(excel.getDefaultSheet()!, sheetName);
    final sheet = excel[sheetName];

    sheet.appendRow([TextCellValue(AppStrings.cashBookTitle)]);
    sheet.appendRow([TextCellValue(reportPeriodLabel(ledger.period))]);
    // Baris pemisah. Harus berisi teks kosong, karena baris yang benar-benar
    // kosong tidak disimpan oleh paket excel.
    sheet.appendRow([TextCellValue('')]);
    sheet.appendRow([
      for (final title in ExportTable.headers) TextCellValue(title),
    ]);

    for (final row in ExportTable.buildRows(ledger)) {
      sheet.appendRow([
        TextCellValue(row.date),
        TextCellValue(row.description),
        _number(row.moneyIn),
        _number(row.moneyOut),
        _number(row.balance),
      ]);
    }

    _boldRow(sheet, 0);
    _boldRow(sheet, headerRowIndex);
    sheet.setColumnWidth(0, 16);
    sheet.setColumnWidth(1, 30);
    for (final column in [2, 3, 4]) {
      sheet.setColumnWidth(column, 18);
    }

    final bytes = excel.encode();
    if (bytes == null) {
      throw StateError('File Excel gagal dibuat.');
    }
    return bytes;
  }

  /// Sel angka. Sel kosong dibiarkan kosong.
  static CellValue? _number(int? amount) {
    return amount == null ? null : IntCellValue(amount);
  }

  /// Menebalkan tulisan di satu baris (lima kolom pertama).
  static void _boldRow(Sheet sheet, int rowIndex) {
    for (var column = 0; column < ExportTable.headers.length; column++) {
      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: column, rowIndex: rowIndex),
          )
          .cellStyle = CellStyle(
        bold: true,
      );
    }
  }
}
