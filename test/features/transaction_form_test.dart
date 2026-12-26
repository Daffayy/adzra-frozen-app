import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/core/formatters.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_app.dart';

void main() {
  late AppDatabase database;
  late TransactionRepository transactionRepository;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    transactionRepository = TransactionRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  /// Mencari kolom isian berdasarkan labelnya.
  Finder field(String label) => find.widgetWithText(TextField, label);

  /// Menekan tombol (menggulir layar dulu kalau tombolnya belum terlihat).
  Future<void> tapButton(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Membuka tab Catat, lalu menekan tombol jenis catatan.
  Future<void> openFormFromRecordTab(WidgetTester tester, String button) async {
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(AppStrings.tabRecord),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  /// Membuka Buku Kas dari Beranda.
  Future<void> openCashBook(WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.openCashBook));
    await tester.pumpAndSettle();
  }

  group('mencatat transaksi baru', () {
    testWidgets('uang keluar tersimpan dan muncul di Buku Kas', (tester) async {
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await tester.enterText(field(AppStrings.amountLabel), '142000');
      await tester.enterText(field(AppStrings.noteLabel), 'Listrik');
      await tapButton(tester, find.text(AppStrings.save));

      expect(find.text(AppStrings.saved), findsOneWidget);
      final saved = await transactionRepository.getAllTransactions();
      expect(saved.length, 1);
      expect(saved.first.type, TransactionType.expense);
      expect(saved.first.amount, 142000);
      expect(saved.first.note, 'Listrik');
      expect(saved.first.date, today);
    });

    testWidgets('tambah modal tersimpan sebagai uang masuk', (tester) async {
      await openFormFromRecordTab(tester, AppStrings.recordCapital);

      await tester.enterText(field(AppStrings.amountLabel), '4000000');
      await tapButton(tester, find.text(AppStrings.save));

      final saved = await transactionRepository.getAllTransactions();
      expect(saved.single.type, TransactionType.capital);
      expect(saved.single.amount, 4000000);
    });

    testWidgets('jumlah uang kosong atau nol ditolak', (tester) async {
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await tapButton(tester, find.text(AppStrings.save));
      expect(find.text(AppStrings.amountInvalid), findsOneWidget);

      await tester.enterText(field(AppStrings.amountLabel), '0');
      await tapButton(tester, find.text(AppStrings.save));
      expect(find.text(AppStrings.amountInvalid), findsOneWidget);

      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });

    testWidgets('kolom jumlah uang hanya menerima angka', (tester) async {
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await tester.enterText(field(AppStrings.amountLabel), '12ab.5');

      final textField = tester.widget<TextField>(field(AppStrings.amountLabel));
      expect(textField.controller!.text, '125');
    });
  });

  group('saran keterangan', () {
    testWidgets('muncul dari keterangan yang pernah dipakai', (tester) async {
      await transactionRepository.addTransaction(
        type: TransactionType.expense,
        date: today,
        amount: 1000,
        note: 'Listrik',
      );
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await tester.enterText(field(AppStrings.noteLabel), 'lis');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Listrik'), findsOneWidget);

      await tester.tap(find.widgetWithText(ListTile, 'Listrik'));
      await tester.pumpAndSettle();

      final textField = tester.widget<TextField>(field(AppStrings.noteLabel));
      expect(textField.controller!.text, 'Listrik');
    });

    testWidgets('keterangan yang tidak cocok tidak ditampilkan', (
      tester,
    ) async {
      await transactionRepository.addTransaction(
        type: TransactionType.expense,
        date: today,
        amount: 1000,
        note: 'Listrik',
      );
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await tester.enterText(field(AppStrings.noteLabel), 'xyz');
      await tester.pumpAndSettle();

      expect(find.byType(ListTile), findsNothing);
    });
  });

  group('mengubah dan menghapus dari Buku Kas', () {
    Future<void> seedListrik() {
      return transactionRepository.addTransaction(
        type: TransactionType.expense,
        date: today,
        amount: 142000,
        note: 'Listrik',
      );
    }

    testWidgets('mengubah nominal mengubah saldo akhir', (tester) async {
      await seedListrik();
      await openCashBook(tester);
      expect(find.text(formatRupiah(-142000)), findsOneWidget); // saldo akhir

      await tester.tap(find.text('Listrik'));
      await tester.pumpAndSettle();
      await tester.enterText(field(AppStrings.amountLabel), '150000');
      await tapButton(tester, find.text(AppStrings.save));

      expect(find.text('- ${formatRupiah(150000)}'), findsOneWidget);
      expect(
        find.text(formatRupiah(-150000)),
        findsOneWidget,
      ); // saldo akhir baru
    });

    testWidgets('menghapus setelah konfirmasi mengembalikan saldo', (
      tester,
    ) async {
      await seedListrik();
      await openCashBook(tester);

      await tester.tap(find.text('Listrik'));
      await tester.pumpAndSettle();
      await tapButton(
        tester,
        find.widgetWithText(OutlinedButton, AppStrings.delete),
      );
      expect(find.text(AppStrings.deleteConfirmTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, AppStrings.delete));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.emptyMonth), findsOneWidget);
      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });

    testWidgets('membatalkan konfirmasi tidak menghapus', (tester) async {
      await seedListrik();
      await openCashBook(tester);

      await tester.tap(find.text('Listrik'));
      await tester.pumpAndSettle();
      await tapButton(
        tester,
        find.widgetWithText(OutlinedButton, AppStrings.delete),
      );
      await tester.tap(find.widgetWithText(TextButton, AppStrings.cancel));
      await tester.pumpAndSettle();

      expect(await transactionRepository.getAllTransactions(), hasLength(1));
    });
  });
}
