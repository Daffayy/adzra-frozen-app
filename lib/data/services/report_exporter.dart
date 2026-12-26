import 'dart:typed_data';

import '../exporters/export_file_name.dart';
import '../exporters/file_sharer.dart';
import '../exporters/report_excel_builder.dart';
import '../exporters/report_pdf_builder.dart';
import '../models/report_models.dart';
import 'report_service.dart';

/// Membuat file laporan (PDF atau Excel) lalu mengirimnya lewat menu bagikan.
class ReportExporter {
  /// Jenis file untuk PDF.
  static const String pdfMimeType = 'application/pdf';

  /// Jenis file untuk Excel (.xlsx).
  static const String excelMimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  final ReportService reportService;
  final FileSharer fileSharer;

  ReportExporter({required this.reportService, required this.fileSharer});

  /// Membuat PDF Buku Kas untuk [period] lalu membukanya di menu bagikan.
  Future<void> sharePdf(ReportPeriod period) async {
    final ledger = await reportService.getExportLedger(period);
    final bytes = await ReportPdfBuilder.build(ledger);
    await fileSharer.shareFile(
      bytes: bytes,
      fileName: exportFileName(period, 'pdf'),
      mimeType: pdfMimeType,
    );
  }

  /// Membuat Excel Buku Kas untuk [period] lalu membukanya di menu bagikan.
  Future<void> shareExcel(ReportPeriod period) async {
    final ledger = await reportService.getExportLedger(period);
    final bytes = Uint8List.fromList(ReportExcelBuilder.build(ledger));
    await fileSharer.shareFile(
      bytes: bytes,
      fileName: exportFileName(period, 'xlsx'),
      mimeType: excelMimeType,
    );
  }
}
