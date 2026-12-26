import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/core/formatters.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/period_balance_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:frozen_food_app/data/exporters/file_sharer.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../helpers/test_app.dart';
import '../helpers/fake_file_sharer.dart';

void main() {
  late AppDatabase database;
  late TransactionRepository transactionRepository;
  late PeriodBalanceRepository periodBalanceRepository;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    transactionRepository = TransactionRepository(database);
    periodBalanceRepository = PeriodBalanceRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  /// Saldo awal bulan ini 1.000.000, lalu hari ini ada penjualan 500.000
  /// dan pengeluaran 142.000. Saldo akhir 1.358.000.
  Future<void> seedToday() async {
    await periodBalanceRepository.setOpeningBalance(
      year: now.year,
      month: now.month,
      openingBalance: 1000000,
    );
    await transactionRepository.addTransaction(
      type: TransactionType.sale,
      date: today,
      amount: 500000,
    );
    await transactionRepository.addTransaction(
      type: TransactionType.expense,
      date: today,
      amount: 142000,
      note: 'Listrik',
    );
  }

  Finder tabLabel(String label) {
    return find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );
  }

  /// Membuka aplikasi lalu pindah ke tab Laporan.
  Future<void> openReportTab(
    WidgetTester tester, {
    FileSharer? fileSharer,
  }) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildTestApp(database, fileSharer: fileSharer));
    await tester.pumpAndSettle();
    await tester.tap(tabLabel(AppStrings.tabReport));
    await tester.pumpAndSettle();
  }

  testWidgets('laporan harian menampilkan ringkasan dan grafik', (
    tester,
  ) async {
    await seedToday();
    await openReportTab(tester);

    // Tanggal tampil di pemilih periode dan di bawah batang grafik harian.
    expect(find.text(formatDate(today)), findsWidgets);
    expect(find.text(formatRupiah(500000)), findsOneWidget); // total masuk
    expect(find.text(formatRupiah(142000)), findsOneWidget); // total keluar
    expect(find.text(formatRupiah(358000)), findsOneWidget); // selisih
    expect(find.text(formatRupiah(1358000)), findsOneWidget); // saldo akhir
    expect(find.byType(BarChart), findsOneWidget);
  });

  testWidgets('laporan tanpa transaksi menampilkan pesan, bukan grafik', (
    tester,
  ) async {
    await openReportTab(tester);

    expect(find.text(AppStrings.reportEmpty), findsOneWidget);
    expect(find.byType(BarChart), findsNothing);
  });

  testWidgets('pindah ke Mingguan dan Bulanan mengganti nama periode', (
    tester,
  ) async {
    await seedToday();
    await openReportTab(tester);

    await tester.tap(find.text(AppStrings.periodWeekly));
    await tester.pumpAndSettle();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    expect(
      find.text('${formatDate(monday)} - ${formatDate(sunday)}'),
      findsOneWidget,
    );
    expect(find.text(formatRupiah(500000)), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);

    await tester.tap(find.text(AppStrings.periodMonthly));
    await tester.pumpAndSettle();
    expect(find.text(formatMonthYear(today)), findsOneWidget);
    expect(find.text(formatRupiah(500000)), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
  });

  testWidgets('tombol periode berikutnya membuka periode kosong', (
    tester,
  ) async {
    await seedToday();
    await openReportTab(tester);

    await tester.tap(find.byTooltip(AppStrings.nextPeriod));
    await tester.pumpAndSettle();

    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    expect(find.text(formatDate(tomorrow)), findsOneWidget);
    expect(find.text(AppStrings.reportEmpty), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.previousPeriod));
    await tester.pumpAndSettle();
    expect(find.text(formatRupiah(500000)), findsOneWidget);
  });

  testWidgets('laporan ikut diperbarui setelah mencatat transaksi baru', (
    tester,
  ) async {
    await openReportTab(tester);
    expect(find.text(AppStrings.reportEmpty), findsOneWidget);

    // Catat uang keluar 50.000 lewat tab Catat.
    await tester.tap(tabLabel(AppStrings.tabRecord));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.recordExpense));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, AppStrings.amountLabel),
      '50000',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.save));
    await tester.pumpAndSettle();

    await tester.tap(tabLabel(AppStrings.tabReport));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.reportEmpty), findsNothing);
    // Total keluar dan selisih (-Rp 50.000) sama-sama dimulai dari angka itu.
    expect(find.text(formatRupiah(50000)), findsOneWidget);
    expect(find.text(formatRupiah(-50000)), findsWidgets);
  });

  group('kirim PDF dan Excel', () {
    testWidgets('Kirim PDF mengirim file laporan periode yang dipilih', (
      tester,
    ) async {
      await seedToday();
      final sharer = FakeFileSharer();
      await openReportTab(tester, fileSharer: sharer);

      await tester.tap(find.text(AppStrings.exportPdf));
      await tester.pumpAndSettle();

      final file = sharer.shared.single;
      final day = DateFormat('yyyy-MM-dd').format(today);
      expect(file.fileName, 'buku_kas_harian_$day.pdf');
      expect(file.mimeType, 'application/pdf');
      expect(file.bytes, isNotEmpty);
    });

    testWidgets('Kirim Excel mengikuti jenis periode yang dipilih', (
      tester,
    ) async {
      await seedToday();
      final sharer = FakeFileSharer();
      await openReportTab(tester, fileSharer: sharer);

      await tester.tap(find.text(AppStrings.periodMonthly));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.exportExcel));
      await tester.pumpAndSettle();

      final month = DateFormat('yyyy-MM').format(today);
      expect(sharer.shared.single.fileName, 'buku_kas_bulanan_$month.xlsx');
    });

    testWidgets('tombol tidak aktif kalau laporan kosong', (tester) async {
      final sharer = FakeFileSharer();
      await openReportTab(tester, fileSharer: sharer);

      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, AppStrings.exportPdf),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('kegagalan mengirim menampilkan pesan ramah', (tester) async {
      await seedToday();
      final sharer = FakeFileSharer()..shouldFail = true;
      await openReportTab(tester, fileSharer: sharer);

      await tester.tap(find.text(AppStrings.exportPdf));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.exportError), findsOneWidget);
    });
  });
}
