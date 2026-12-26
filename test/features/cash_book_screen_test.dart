import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/core/formatters.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/period_balance_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_app.dart';

void main() {
  late AppDatabase database;
  late TransactionRepository transactionRepository;
  late PeriodBalanceRepository periodBalanceRepository;

  /// Bulan ini (tanggal 1), karena Beranda dan Buku Kas selalu mulai dari bulan ini.
  final now = DateTime.now();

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

  /// Mengisi saldo awal 1.000.000 bulan ini, dengan penjualan 500.000 dan
  /// pengeluaran 200.000 hari ini. Saldo akhirnya 1.300.000.
  Future<void> seedThisMonth() async {
    await periodBalanceRepository.setOpeningBalance(
      year: now.year,
      month: now.month,
      openingBalance: 1000000,
    );
    final today = DateTime(now.year, now.month, now.day);
    await transactionRepository.addTransaction(
      type: TransactionType.sale,
      date: today,
      amount: 500000,
    );
    await transactionRepository.addTransaction(
      type: TransactionType.expense,
      date: today,
      amount: 200000,
      note: 'Listrik',
    );
  }

  testWidgets('Beranda menampilkan saldo dan ringkasan hari ini', (
    tester,
  ) async {
    await seedThisMonth();

    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();

    expect(find.text(formatRupiah(1300000)), findsOneWidget);
    expect(find.text(formatRupiah(500000)), findsOneWidget);
    expect(find.text(formatRupiah(200000)), findsOneWidget);
  });

  testWidgets(
    'Buku Kas menampilkan saldo awal, baris transaksi, dan saldo akhir',
    (tester) async {
      await seedThisMonth();

      await tester.pumpWidget(buildTestApp(database));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.openCashBook));
      await tester.pumpAndSettle();

      expect(find.text(formatMonthYear(now)), findsOneWidget);
      expect(find.text(formatRupiah(1000000)), findsOneWidget); // saldo awal
      expect(find.text(AppStrings.typeSale), findsOneWidget);
      expect(find.text('Listrik'), findsOneWidget);
      expect(find.text('+ ${formatRupiah(500000)}'), findsOneWidget);
      expect(find.text('- ${formatRupiah(200000)}'), findsOneWidget);
      expect(find.text(formatRupiah(1300000)), findsOneWidget); // saldo akhir
    },
  );

  testWidgets('Buku Kas bulan kosong menampilkan pesan ramah', (tester) async {
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.openCashBook));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.emptyMonth), findsOneWidget);
  });

  testWidgets('owner bisa mengubah saldo awal', (tester) async {
    await seedThisMonth();

    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.openCashBook));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.changeButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '2000000');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(find.text(formatRupiah(2000000)), findsOneWidget); // saldo awal baru
    expect(
      find.text(formatRupiah(2300000)),
      findsOneWidget,
    ); // saldo akhir baru
  });

  testWidgets('saldo awal kosong ditolak dengan pesan', (tester) async {
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.openCashBook));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.changeButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.invalidNumber), findsOneWidget);
  });

  testWidgets('tombol bulan berikutnya memindahkan Buku Kas', (tester) async {
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.openCashBook));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AppStrings.nextMonth));
    await tester.pumpAndSettle();

    final nextMonth = DateTime(now.year, now.month + 1);
    expect(find.text(formatMonthYear(nextMonth)), findsOneWidget);
  });
}
