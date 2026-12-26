import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/app_strings.dart';
import '../../core/formatters.dart';
import '../../core/report_period_label.dart';
import '../models/export_ledger.dart';
import 'export_table.dart';

/// Membuat file PDF Buku Kas untuk satu periode.
class ReportPdfBuilder {
  const ReportPdfBuilder._();

  /// Membuat isi file PDF.
  static Future<Uint8List> build(ExportLedger ledger) async {
    final document = pw.Document();

    // Uang masuk, uang keluar, dan saldo ditulis rata kanan.
    final headers = ExportTable.headers;
    final data = [
      for (final row in ExportTable.buildRows(ledger))
        [
          row.date,
          row.description,
          _money(row.moneyIn),
          _money(row.moneyOut),
          _money(row.balance),
        ],
    ];

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            AppStrings.cashBookTitle,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            reportPeriodLabel(ledger.period),
            style: const pw.TextStyle(fontSize: 14),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: data,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellAlignments: {
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
            },
          ),
        ],
      ),
    );

    return document.save();
  }

  /// Teks uang untuk satu sel. Sel kosong dibiarkan kosong.
  static String _money(int? amount) {
    return amount == null ? '' : formatRupiah(amount);
  }
}
