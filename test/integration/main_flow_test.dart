import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/app.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/core/formatters.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/providers/data_providers.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:frozen_food_app/features/intro/providers/intro_providers.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../features/intro_test.dart' show FakeIntroService;
import '../helpers/fake_backup.dart';
import '../helpers/fake_file_sharer.dart';

/// Alur harian owner dari awal sampai akhir, dijalankan lewat layar seperti
/// yang dilakukan owner di ponsel:
///
/// petunjuk -> isi produk -> isi saldo awal -> catat penjualan -> catat uang
/// keluar -> cek Beranda dan Buku Kas -> lihat laporan -> kirim PDF dan Excel
/// -> backup.
///
/// Ini test widget biasa (database di memori, pengirim file dan backup
/// tiruan), jadi bisa dijalankan dengan `flutter test` tanpa ponsel.
void main() {
  late AppDatabase database;
  late FakeFileSharer sharer;
  late FakeBackupService backupService;
  late FakeIntroService intro;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    sharer = FakeFileSharer();
    backupService = FakeBackupService(database);
    intro = FakeIntroService();
  });

  tearDown(() async {
    await database.close();
  });

  Finder tab(String label) {
    return find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(tab(label));
    await tester.pumpAndSettle();
  }

  /// Menggulir layar sampai [target] terlihat penuh.
  ///
  /// Kalau widget belum dibuat (daftar membuat isi sedikit demi sedikit),
  /// layar digulir dulu sampai widget itu muncul.
  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        200,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
    }
    // Layar tanpa area gulir tidak terpengaruh oleh ensureVisible.
    await tester.ensureVisible(target.first);
    await tester.pumpAndSettle();
  }

  /// Menggulir layar sampai tulisan terlihat, lalu menekannya.
  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text);
    await scrollTo(tester, target);
    await tester.tap(target.first);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String label, String value) async {
    final field = find.widgetWithText(TextField, label);
    await scrollTo(tester, field);
    await tester.enterText(field, value);
    await tester.pumpAndSettle();
  }

  /// Menekan tombol Simpan di form (bukan tombol Simpan di dialog).
  Future<void> tapSave(WidgetTester tester) async {
    final button = find.widgetWithText(ElevatedButton, AppStrings.save);
    await scrollTo(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  void goBack(WidgetTester tester) {
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  }

  testWidgets('alur harian owner dari petunjuk sampai backup', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          introServiceProvider.overrideWithValue(intro),
          fileSharerProvider.overrideWithValue(sharer),
          backupServiceProvider.overrideWithValue(backupService),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Pertama kali dibuka: petunjuk tampil, lalu ditutup.
    expect(find.text(AppStrings.introTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.introStart));
    await tester.pumpAndSettle();
    expect(tab(AppStrings.tabHome), findsOneWidget);

    // 2. Isi daftar produk: Nugget, harga 25.000, stok 20.
    await openTab(tester, AppStrings.tabMore);
    await tapText(tester, AppStrings.productMenu);
    await tapText(tester, AppStrings.addProduct);
    await fill(tester, AppStrings.productNameLabel, 'Nugget');
    await fill(tester, AppStrings.productPriceLabel, '25000');
    await fill(tester, AppStrings.initialStockLabel, '20');
    await tapSave(tester);
    expect(find.text('Nugget'), findsOneWidget);
    expect(find.text('${AppStrings.stockText}: 20 pcs'), findsOneWidget);
    goBack(tester);
    await tester.pumpAndSettle();

    // 3. Isi saldo awal bulan ini: 1.000.000.
    await openTab(tester, AppStrings.tabHome);
    await tapText(tester, AppStrings.openCashBook);
    await tapText(tester, AppStrings.changeButton);
    await tester.enterText(find.byType(TextField), '1000000');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(find.text(formatRupiah(1000000)), findsWidgets);
    goBack(tester);
    await tester.pumpAndSettle();

    // 4. Catat penjualan: 2 Nugget x 25.000 = 50.000.
    await openTab(tester, AppStrings.tabRecord);
    await tapText(tester, AppStrings.recordSale);
    await tapText(tester, AppStrings.addSaleProduct);
    await tester.tap(find.widgetWithText(ListTile, 'Nugget'));
    await tester.pumpAndSettle();
    await fill(tester, AppStrings.saleQuantityLabel, '2');
    expect(find.text(formatRupiah(50000)), findsWidgets);
    await tapSave(tester);

    // 5. Catat uang keluar: listrik 142.000.
    await tapText(tester, AppStrings.recordExpense);
    await fill(tester, AppStrings.amountLabel, '142000');
    await fill(tester, AppStrings.noteLabel, 'Listrik');
    await tapSave(tester);

    // 6. Beranda: saldo = 1.000.000 + 50.000 - 142.000 = 908.000.
    await openTab(tester, AppStrings.tabHome);
    expect(find.text(formatRupiah(908000)), findsOneWidget);
    expect(find.text(formatRupiah(50000)), findsOneWidget); // masuk hari ini
    expect(find.text(formatRupiah(142000)), findsOneWidget); // keluar hari ini

    // 7. Buku Kas: kedua transaksi tampil dengan saldo berjalan.
    await tapText(tester, AppStrings.openCashBook);
    expect(
      find.text('${AppStrings.typeSale} (${AppStrings.orderTypeWalkIn})'),
      findsOneWidget,
    );
    expect(find.text('Listrik'), findsOneWidget);
    expect(find.text('+ ${formatRupiah(50000)}'), findsOneWidget);
    expect(find.text('- ${formatRupiah(142000)}'), findsOneWidget);
    expect(find.text(formatRupiah(908000)), findsWidgets);
    goBack(tester);
    await tester.pumpAndSettle();

    // 8. Laporan harian: total, selisih, dan saldo akhir.
    await openTab(tester, AppStrings.tabReport);
    expect(find.text(formatRupiah(50000)), findsOneWidget); // total masuk
    expect(find.text(formatRupiah(142000)), findsOneWidget); // total keluar
    expect(find.text(formatRupiah(-92000)), findsOneWidget); // selisih
    expect(find.text(formatRupiah(908000)), findsOneWidget); // saldo akhir

    // 9. Kirim PDF dan Excel.
    await tapText(tester, AppStrings.exportPdf);
    await tapText(tester, AppStrings.exportExcel);
    expect(sharer.shared.map((file) => file.mimeType), [
      'application/pdf',
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    ]);
    expect(sharer.shared.first.fileName, startsWith('buku_kas_harian_'));
    expect(sharer.shared.last.fileName, endsWith('.xlsx'));

    // 10. Backup.
    await openTab(tester, AppStrings.tabMore);
    await tapText(tester, AppStrings.backupMenu);
    await tapText(tester, AppStrings.backupNow);
    expect(backupService.backupCalls, 1);

    // Data di database sesuai dengan yang dicatat lewat layar.
    final products = await ProductRepository(database).getAllProducts();
    expect(products.single.stock, 18); // 20 - 2 terjual
    final transactions = await TransactionRepository(database)
        .getAllTransactions();
    expect(transactions.map((t) => t.amount), [50000, 142000]);
  });
}
