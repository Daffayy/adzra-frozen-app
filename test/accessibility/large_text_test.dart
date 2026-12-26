import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/app.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/providers/data_providers.dart';
import 'package:frozen_food_app/data/repositories/cash_entry_repository.dart';
import 'package:frozen_food_app/data/repositories/period_balance_repository.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:frozen_food_app/data/repositories/sale_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:frozen_food_app/features/intro/providers/intro_providers.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/fake_backup.dart';
import '../helpers/test_app.dart';

/// Memeriksa bahwa tidak ada layar yang terpotong atau meluap saat owner
/// memakai layar ponsel sempit (lebar 360) dan huruf diperbesar 2 kali
/// lewat pengaturan ponsel.
///
/// Kalau tulisan meluap, Flutter melaporkan error "RenderFlex overflowed"
/// dan test gagal.
void main() {
  late AppDatabase database;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());

    final nuggetId = await ProductRepository(database).addProduct(
      name: 'Nugget Ayam Crispy Isi Banyak',
      unit: 'pack',
      sellPrice: 125000,
      stock: 20,
    );
    await PeriodBalanceRepository(database).setOpeningBalance(
      year: now.year,
      month: now.month,
      openingBalance: 1234567890,
    );
    await SaleRepository(database).addSale(
      date: today,
      orderType: OrderType.walkIn,
      items: [
        NewTransactionItem(productId: nuggetId, quantity: 3, unitPrice: 125000),
      ],
    );
    await CashEntryRepository(database).addEntry(
      type: TransactionType.expense,
      date: today,
      amount: 1000000,
      note: 'Pembelian dari supplier Cinta Fahim',
      purchase: StockPurchase(productId: nuggetId, quantity: 20),
    );
    await CashEntryRepository(database).addEntry(
      type: TransactionType.capital,
      date: today,
      amount: 4000000,
      note: 'Tambah modal',
    );
    await TransactionRepository(database).getAllTransactions();
  });

  tearDown(() async {
    await database.close();
  });

  /// Membuka aplikasi di layar sempit dengan huruf besar.
  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400); // 360 x 800 dp
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          introSeenProvider.overrideWith((ref) => true),
          backupServiceProvider.overrideWithValue(FakeBackupService(database)),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Menekan tombol atau tulisan, menggulir layar dulu kalau belum terlihat.
  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text);
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.pumpAndSettle();
    await tester.tap(target.first);
    await tester.pumpAndSettle();
  }

  testWidgets('Beranda', (tester) async {
    await openApp(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Buku Kas', (tester) async {
    await openApp(tester);
    await tapText(tester, AppStrings.openCashBook);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Tab Catat', (tester) async {
    await openApp(tester);
    await openTab(tester, AppStrings.tabRecord);

    expect(tester.takeException(), isNull);
  });

  testWidgets('form penjualan dengan satu produk', (tester) async {
    await openApp(tester);
    await openTab(tester, AppStrings.tabRecord);
    await tapText(tester, AppStrings.recordSale);
    await tapText(tester, AppStrings.addSaleProduct);
    expect(tester.takeException(), isNull); // daftar pilihan produk
    await tapText(tester, 'Nugget Ayam Crispy Isi Banyak');

    expect(tester.takeException(), isNull);
  });

  testWidgets('form uang keluar dengan pembelian stok', (tester) async {
    await openApp(tester);
    await openTab(tester, AppStrings.tabRecord);
    await tapText(tester, AppStrings.recordExpense);
    await tapText(tester, AppStrings.purchasePickProduct);
    await tapText(tester, 'Nugget Ayam Crispy Isi Banyak');

    expect(tester.takeException(), isNull);
  });

  testWidgets('form tambah modal', (tester) async {
    await openApp(tester);
    await openTab(tester, AppStrings.tabRecord);
    await tapText(tester, AppStrings.recordCapital);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Laporan harian, mingguan, dan bulanan', (tester) async {
    await openApp(tester);
    await openTab(tester, AppStrings.tabReport);
    expect(tester.takeException(), isNull);

    await tapText(tester, AppStrings.periodWeekly);
    expect(tester.takeException(), isNull);

    await tapText(tester, AppStrings.periodMonthly);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lainnya, Daftar Produk, dan form produk', (tester) async {
    await openApp(tester);
    await openTab(tester, AppStrings.tabMore);
    expect(tester.takeException(), isNull);

    await tapText(tester, AppStrings.productMenu);
    expect(tester.takeException(), isNull);

    await tapText(tester, 'Nugget Ayam Crispy Isi Banyak');
    expect(tester.takeException(), isNull);
  });

  testWidgets('layar Backup dan dialog pulihkan', (tester) async {
    await openApp(tester);
    await openTab(tester, AppStrings.tabMore);
    await tapText(tester, AppStrings.backupMenu);
    expect(tester.takeException(), isNull);

    await tapText(tester, AppStrings.restoreNow);
    expect(tester.takeException(), isNull);
  });

  testWidgets('buildTestApp tetap berfungsi dengan huruf besar', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('petunjuk layar pertama', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          introSeenProvider.overrideWith((ref) => false),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.introTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
