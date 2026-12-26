import 'dart:convert';

import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/exporters/export_file_name.dart';
import 'package:frozen_food_app/data/exporters/export_table.dart';
import 'package:frozen_food_app/data/exporters/report_excel_builder.dart';
import 'package:frozen_food_app/data/exporters/report_pdf_builder.dart';
import 'package:frozen_food_app/data/models/export_ledger.dart';
import 'package:frozen_food_app/data/models/report_models.dart';
import 'package:frozen_food_app/data/repositories/period_balance_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:frozen_food_app/data/services/cash_book_service.dart';
import 'package:frozen_food_app/data/services/report_exporter.dart';
import 'package:frozen_food_app/data/services/report_service.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/fake_file_sharer.dart';

void main() {
  late AppDatabase database;
  late TransactionRepository transactionRepository;
  late PeriodBalanceRepository periodBalanceRepository;
  late ReportService reportService;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    transactionRepository = TransactionRepository(database);
    periodBalanceRepository = PeriodBalanceRepository(database);
    reportService = ReportService(
      transactionRepository: transactionRepository,
      cashBookService: CashBookService(
        transactionRepository: transactionRepository,
        periodBalanceRepository: periodBalanceRepository,
      ),
    );
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> add(
    DateTime date,
    TransactionType type,
    int amount, {
    String note = '',
  }) {
    return transactionRepository.addTransaction(
      type: type,
      date: date,
      amount: amount,
      note: note,
    );
  }

  /// Saldo awal Oktober 1.000.000, dengan tiga transaksi di minggu 12-18 Oktober.
  Future<ExportLedger> seedWeekLedger() async {
    await periodBalanceRepository.setOpeningBalance(
      year: 2026,
      month: 10,
      openingBalance: 1000000,
    );
    await add(DateTime(2026, 10, 5), TransactionType.sale, 400000);
    await add(DateTime(2026, 10, 12), TransactionType.sale, 500000);
    await add(
      DateTime(2026, 10, 14),
      TransactionType.expense,
      142000,
      note: 'Listrik',
    );
    await add(DateTime(2026, 10, 16), TransactionType.capital, 100000);
    await add(DateTime(2026, 10, 20), TransactionType.sale, 999999);

    return reportService.getExportLedger(
      ReportPeriod.forDate(ReportPeriodType.weekly, DateTime(2026, 10, 14)),
    );
  }

  group('exportFileName', () {
    test('harian, mingguan, dan bulanan', () {
      expect(
        exportFileName(
          ReportPeriod.forDate(ReportPeriodType.daily, DateTime(2026, 10, 17)),
          'pdf',
        ),
        'buku_kas_harian_2026-10-17.pdf',
      );
      expect(
        exportFileName(
          ReportPeriod.forDate(ReportPeriodType.weekly, DateTime(2026, 10, 17)),
          'xlsx',
        ),
        'buku_kas_mingguan_2026-10-12_sd_2026-10-18.xlsx',
      );
      expect(
        exportFileName(
          ReportPeriod.forDate(
            ReportPeriodType.monthly,
            DateTime(2026, 10, 17),
          ),
          'pdf',
        ),
        'buku_kas_bulanan_2026-10.pdf',
      );
    });
  });

  group('ReportService.getExportLedger', () {
    test('saldo awal periode adalah saldo sebelum hari pertama', () async {
      final ledger = await seedWeekLedger();

      // 1.000.000 + 400.000 (tanggal 5). Transaksi tanggal 12 ke atas belum ikut.
      expect(ledger.openingBalance, 1400000);
    });

    test(
      'hanya memuat transaksi di dalam periode, dengan saldo berjalan',
      () async {
        final ledger = await seedWeekLedger();

        expect(ledger.rows.length, 3);
        expect(ledger.rows.map((row) => row.balance), [
          1900000,
          1758000,
          1858000,
        ]);
        expect(ledger.totalMoneyIn, 600000);
        expect(ledger.totalMoneyOut, 142000);
        expect(ledger.closingBalance, 1858000);
      },
    );

    test('periode kosong: saldo akhir sama dengan saldo awal', () async {
      await periodBalanceRepository.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 750000,
      );

      final ledger = await reportService.getExportLedger(
        ReportPeriod.forDate(ReportPeriodType.daily, DateTime(2026, 10, 17)),
      );

      expect(ledger.rows, isEmpty);
      expect(ledger.openingBalance, 750000);
      expect(ledger.closingBalance, 750000);
    });

    test('saldo akhir ekspor sama dengan saldo akhir laporan', () async {
      final ledger = await seedWeekLedger();
      final report = await reportService.getReport(ledger.period);

      expect(ledger.closingBalance, report.closingBalance);
    });
  });

  group('ExportTable', () {
    test('urutan baris: saldo awal, transaksi, total, saldo akhir', () async {
      final ledger = await seedWeekLedger();

      final rows = ExportTable.buildRows(ledger);

      expect(rows.length, 3 + 3);
      expect(rows.first.description, AppStrings.openingBalance);
      expect(rows.first.balance, 1400000);
      expect(rows[1].description, AppStrings.typeSale);
      expect(rows[1].moneyIn, 500000);
      expect(rows[1].moneyOut, isNull);
      expect(rows[2].description, 'Listrik');
      expect(rows[2].moneyOut, 142000);
      expect(rows[rows.length - 2].description, AppStrings.totalLabel);
      expect(rows[rows.length - 2].moneyIn, 600000);
      expect(rows[rows.length - 2].moneyOut, 142000);
      expect(rows.last.description, AppStrings.closingBalance);
      expect(rows.last.balance, 1858000);
    });
  });

  group('ReportExcelBuilder', () {
    test('isi lembar kerja: judul, baris tabel, dan total', () async {
      final ledger = await seedWeekLedger();

      final decoded = Excel.decodeBytes(ReportExcelBuilder.build(ledger));
      final sheet = decoded[ReportExcelBuilder.sheetName];

      // Hanya satu lembar kerja.
      expect(decoded.tables.keys, [ReportExcelBuilder.sheetName]);
      // Judul + periode + baris kosong + judul kolom + 6 baris tabel.
      expect(sheet.maxRows, 4 + 6);

      String text(int row, int column) {
        final value = sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: column, rowIndex: row),
            )
            .value;
        return value?.toString() ?? '';
      }

      expect(text(0, 0), AppStrings.cashBookTitle);
      expect(text(ReportExcelBuilder.headerRowIndex, 0), AppStrings.dateLabel);
      expect(
        text(ReportExcelBuilder.headerRowIndex, 4),
        AppStrings.balanceLabel,
      );
      // Baris Saldo awal.
      expect(text(4, 1), AppStrings.openingBalance);
      expect(text(4, 4), '1400000');
      // Baris Listrik.
      expect(text(6, 1), 'Listrik');
      expect(text(6, 3), '142000');
      // Baris Total dan Saldo akhir.
      expect(text(8, 2), '600000');
      expect(text(8, 3), '142000');
      expect(text(9, 4), '1858000');
    });
  });

  group('ReportPdfBuilder', () {
    test('menghasilkan file PDF yang utuh', () async {
      final ledger = await seedWeekLedger();

      final bytes = await ReportPdfBuilder.build(ledger);

      expect(bytes, isNotEmpty);
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
      expect(ascii.decode(bytes.sublist(bytes.length - 6)).trim(), '%%EOF');
    });

    test('periode kosong tetap menghasilkan PDF', () async {
      final ledger = await reportService.getExportLedger(
        ReportPeriod.forDate(ReportPeriodType.daily, DateTime(2026, 10, 17)),
      );

      final bytes = await ReportPdfBuilder.build(ledger);

      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });

  group('ReportExporter', () {
    late FakeFileSharer sharer;
    late ReportExporter exporter;

    setUp(() {
      sharer = FakeFileSharer();
      exporter = ReportExporter(
        reportService: reportService,
        fileSharer: sharer,
      );
    });

    test(
      'sharePdf mengirim file PDF dengan nama dan jenis yang benar',
      () async {
        final period = (await seedWeekLedger()).period;

        await exporter.sharePdf(period);

        final file = sharer.shared.single;
        expect(file.fileName, 'buku_kas_mingguan_2026-10-12_sd_2026-10-18.pdf');
        expect(file.mimeType, ReportExporter.pdfMimeType);
        expect(ascii.decode(file.bytes.sublist(0, 5)), '%PDF-');
      },
    );

    test(
      'shareExcel mengirim file xlsx dengan nama dan jenis yang benar',
      () async {
        final period = (await seedWeekLedger()).period;

        await exporter.shareExcel(period);

        final file = sharer.shared.single;
        expect(
          file.fileName,
          'buku_kas_mingguan_2026-10-12_sd_2026-10-18.xlsx',
        );
        expect(file.mimeType, ReportExporter.excelMimeType);
        // File .xlsx adalah arsip zip, yang selalu diawali huruf "PK".
        expect(ascii.decode(file.bytes.sublist(0, 2)), 'PK');
      },
    );
  });
}
