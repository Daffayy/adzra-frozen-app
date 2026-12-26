import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/cash_entry_repository.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:frozen_food_app/data/repositories/sale_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_app.dart';

void main() {
  late AppDatabase database;
  late ProductRepository productRepository;
  late TransactionRepository transactionRepository;
  late CashEntryRepository entryRepository;

  late int nuggetId;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    productRepository = ProductRepository(database);
    transactionRepository = TransactionRepository(database);
    entryRepository = CashEntryRepository(database);

    nuggetId = await productRepository.addProduct(
      name: 'Nugget',
      unit: 'pcs',
      sellPrice: 25000,
      stock: 5,
    );
  });

  tearDown(() async {
    await database.close();
  });

  /// Layar dibuat tinggi supaya semua isian langsung terlihat di test.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<int> stockOf(String name) async {
    final products = await productRepository.getAllProducts();
    return products.firstWhere((product) => product.name == name).stock;
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  /// Membuka tab Catat, lalu menekan tombol jenis catatan.
  Future<void> openFormFromRecordTab(WidgetTester tester, String button) async {
    useTallScreen(tester);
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

  /// Memilih produk lewat tombol Pilih Produk.
  Future<void> pickProduct(WidgetTester tester, String name) async {
    await tester.tap(find.text(AppStrings.purchasePickProduct));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, name));
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.save));
    await tester.pumpAndSettle();
  }

  /// Membuat pembelian 20 Nugget (Rp 1.000.000, keterangan "NSS") lalu membuka
  /// barisnya di Buku Kas. Stok setelah pembelian: 25.
  Future<int> seedPurchaseAndOpenRow(WidgetTester tester) async {
    final id = await entryRepository.addEntry(
      type: TransactionType.expense,
      date: today,
      amount: 1000000,
      note: 'NSS',
      purchase: StockPurchase(productId: nuggetId, quantity: 20),
    );
    useTallScreen(tester);
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.openCashBook));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NSS'));
    await tester.pumpAndSettle();
    return id;
  }

  group('mencatat pembelian dari supplier', () {
    testWidgets('uang keluar dengan produk menambah stok', (tester) async {
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await tester.enterText(field(AppStrings.amountLabel), '1000000');
      await tester.enterText(field(AppStrings.noteLabel), 'NSS');
      await pickProduct(tester, 'Nugget');
      await tester.enterText(field(AppStrings.purchaseQuantityLabel), '20');
      await tapSave(tester);

      expect(find.text(AppStrings.saved), findsOneWidget);
      expect(await stockOf('Nugget'), 25);
      final saved = (await transactionRepository.getAllTransactions()).single;
      expect(saved.type, TransactionType.expense);
      expect(saved.amount, 1000000);
      expect(saved.note, 'NSS');
    });

    testWidgets('jumlah barang awalnya 1 setelah produk dipilih', (
      tester,
    ) async {
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await pickProduct(tester, 'Nugget');

      final quantityField = tester.widget<TextField>(
        field(AppStrings.purchaseQuantityLabel),
      );
      expect(quantityField.controller!.text, '1');
    });

    testWidgets('tanpa memilih produk, stok tidak berubah', (tester) async {
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await tester.enterText(field(AppStrings.amountLabel), '142000');
      await tapSave(tester);

      expect(await stockOf('Nugget'), 5);
      expect(await transactionRepository.getAllTransactions(), hasLength(1));
    });

    testWidgets('jumlah barang 0 ditolak dengan pesan', (tester) async {
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await tester.enterText(field(AppStrings.amountLabel), '1000');
      await pickProduct(tester, 'Nugget');
      await tester.enterText(field(AppStrings.purchaseQuantityLabel), '0');
      await tapSave(tester);

      expect(find.text(AppStrings.purchaseQuantityInvalid), findsOneWidget);
      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });

    testWidgets('pilihan produk bisa dibatalkan', (tester) async {
      await openFormFromRecordTab(tester, AppStrings.recordExpense);
      await pickProduct(tester, 'Nugget');

      await tester.tap(find.byTooltip(AppStrings.purchaseRemoveProduct));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.purchasePickProduct), findsOneWidget);
      expect(field(AppStrings.purchaseQuantityLabel), findsNothing);
    });

    testWidgets('tanpa produk aktif muncul pesan', (tester) async {
      await productRepository.setProductActive(id: nuggetId, isActive: false);
      await openFormFromRecordTab(tester, AppStrings.recordExpense);

      await tester.tap(find.text(AppStrings.purchasePickProduct));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.noProductsToPick), findsOneWidget);
    });

    testWidgets('tambah modal tidak punya bagian pembelian stok', (
      tester,
    ) async {
      await openFormFromRecordTab(tester, AppStrings.recordCapital);

      expect(find.text(AppStrings.purchaseSectionTitle), findsNothing);
    });
  });

  group('mengubah dan menghapus pembelian dari Buku Kas', () {
    testWidgets('form ubah menampilkan produk dan jumlah yang tersimpan', (
      tester,
    ) async {
      await seedPurchaseAndOpenRow(tester);

      expect(find.textContaining('Nugget'), findsOneWidget);
      final quantityField = tester.widget<TextField>(
        field(AppStrings.purchaseQuantityLabel),
      );
      expect(quantityField.controller!.text, '20');
    });

    testWidgets('mengubah jumlah menyesuaikan stok', (tester) async {
      await seedPurchaseAndOpenRow(tester);
      expect(await stockOf('Nugget'), 25);

      await tester.enterText(field(AppStrings.purchaseQuantityLabel), '12');
      await tapSave(tester);

      expect(await stockOf('Nugget'), 17);
    });

    testWidgets('membatalkan pilihan produk saat ubah mengembalikan stok', (
      tester,
    ) async {
      await seedPurchaseAndOpenRow(tester);

      await tester.tap(find.byTooltip(AppStrings.purchaseRemoveProduct));
      await tester.pumpAndSettle();
      await tapSave(tester);

      expect(await stockOf('Nugget'), 5);
    });

    testWidgets('menghapus pembelian mengurangi stok kembali', (tester) async {
      await seedPurchaseAndOpenRow(tester);

      await tester.tap(find.widgetWithText(OutlinedButton, AppStrings.delete));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, AppStrings.delete));
      await tester.pumpAndSettle();

      expect(await stockOf('Nugget'), 5);
      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });

    testWidgets('menghapus pembelian yang barangnya sudah terjual ditolak', (
      tester,
    ) async {
      await entryRepository.addEntry(
        type: TransactionType.expense,
        date: today,
        amount: 1000000,
        note: 'NSS',
        purchase: StockPurchase(productId: nuggetId, quantity: 20),
      ); // stok 25
      await SaleRepository(database).addSale(
        date: today,
        orderType: OrderType.walkIn,
        items: [
          NewTransactionItem(
            productId: nuggetId,
            quantity: 20,
            unitPrice: 25000,
          ),
        ],
      ); // stok 5

      useTallScreen(tester);
      await tester.pumpWidget(buildTestApp(database));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.openCashBook));
      await tester.pumpAndSettle();
      await tester.tap(find.text('NSS'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, AppStrings.delete));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, AppStrings.delete));
      await tester.pumpAndSettle();

      expect(
        find.text(AppStrings.cannotReverseStock('Nugget', 5, 'pcs')),
        findsOneWidget,
      );
      expect(await stockOf('Nugget'), 5);
      expect(await transactionRepository.getAllTransactions(), hasLength(2));
    });
  });
}
