import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/core/formatters.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:frozen_food_app/data/repositories/sale_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_app.dart';

void main() {
  late AppDatabase database;
  late ProductRepository productRepository;
  late TransactionRepository transactionRepository;
  late SaleRepository saleRepository;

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
    saleRepository = SaleRepository(database);

    nuggetId = await productRepository.addProduct(
      name: 'Nugget',
      unit: 'pcs',
      sellPrice: 25000,
      stock: 20,
    );
    await productRepository.addProduct(
      name: 'Sosis',
      unit: 'pack',
      sellPrice: 15000,
      stock: 10,
    );
    await productRepository.addProduct(
      name: 'Bakso',
      unit: 'pcs',
      sellPrice: 12000,
      stock: 5,
    );
    final oldId = await productRepository.addProduct(
      name: 'Produk Lama',
      unit: 'pcs',
      sellPrice: 1000,
      stock: 3,
    );
    await productRepository.setProductActive(id: oldId, isActive: false);
  });

  tearDown(() async {
    await database.close();
  });

  /// Layar dibuat tinggi supaya semua kartu produk langsung terlihat di test.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<int> stockOf(String name) async {
    final products = await productRepository.getAllProducts();
    return products.firstWhere((product) => product.name == name).stock;
  }

  /// Membuka tab Catat, lalu form Penjualan.
  Future<void> openSaleForm(WidgetTester tester) async {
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
    await tester.tap(find.text(AppStrings.recordSale));
    await tester.pumpAndSettle();
  }

  /// Memilih satu produk lewat tombol Tambah Produk.
  Future<void> addProductLine(WidgetTester tester, String name) async {
    await tester.tap(find.text(AppStrings.addSaleProduct));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, name));
    await tester.pumpAndSettle();
  }

  /// Mengisi kolom ke-[index] dengan label tertentu (0 = produk pertama).
  Future<void> fillField(
    WidgetTester tester,
    String label,
    int index,
    String value,
  ) async {
    await tester.enterText(
      find.widgetWithText(TextField, label).at(index),
      value,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.save));
    await tester.pumpAndSettle();
  }

  group('mencatat penjualan baru', () {
    testWidgets(
      'menjual 3 produk sekaligus: total otomatis dan stok berkurang',
      (tester) async {
        await openSaleForm(tester);

        await addProductLine(tester, 'Nugget');
        await addProductLine(tester, 'Sosis');
        await addProductLine(tester, 'Bakso');
        await fillField(tester, AppStrings.saleQuantityLabel, 0, '2');
        await fillField(tester, AppStrings.saleQuantityLabel, 1, '3');
        await fillField(tester, AppStrings.saleQuantityLabel, 2, '1');

        // 2 x 25.000 + 3 x 15.000 + 1 x 12.000
        expect(find.text(formatRupiah(107000)), findsOneWidget);

        await tapSave(tester);

        expect(find.text(AppStrings.saved), findsOneWidget);
        final sale = (await transactionRepository.getAllTransactions()).single;
        expect(sale.type, TransactionType.sale);
        expect(sale.amount, 107000);
        expect(sale.date, today);
        expect(await stockOf('Nugget'), 18);
        expect(await stockOf('Sosis'), 7);
        expect(await stockOf('Bakso'), 4);
      },
    );

    testWidgets('harga satuan bisa diubah dan dipakai untuk total', (
      tester,
    ) async {
      await openSaleForm(tester);

      await addProductLine(tester, 'Nugget');
      await fillField(tester, AppStrings.saleQuantityLabel, 0, '2');
      await fillField(tester, AppStrings.saleUnitPriceLabel, 0, '20000');
      await tapSave(tester);

      expect(
        (await transactionRepository.getAllTransactions()).single.amount,
        40000,
      );
    });

    testWidgets(
      'produk nonaktif dan produk yang sudah dipilih tidak muncul di daftar',
      (tester) async {
        await openSaleForm(tester);
        await addProductLine(tester, 'Nugget');

        await tester.tap(find.text(AppStrings.addSaleProduct));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(ListTile, 'Sosis'), findsOneWidget);
        expect(find.widgetWithText(ListTile, 'Nugget'), findsNothing);
        expect(find.widgetWithText(ListTile, 'Produk Lama'), findsNothing);
      },
    );

    testWidgets(
      'stok kurang ditolak dengan pesan dan tidak ada yang tersimpan',
      (tester) async {
        await openSaleForm(tester);

        await addProductLine(tester, 'Nugget');
        await addProductLine(tester, 'Bakso');
        await fillField(tester, AppStrings.saleQuantityLabel, 0, '2');
        await fillField(tester, AppStrings.saleQuantityLabel, 1, '6'); // stok 5
        await tapSave(tester);

        expect(
          find.text(AppStrings.insufficientStock('Bakso', 5, 'pcs')),
          findsOneWidget,
        );
        expect(await transactionRepository.getAllTransactions(), isEmpty);
        expect(await stockOf('Nugget'), 20);
        expect(await stockOf('Bakso'), 5);
      },
    );

    testWidgets('tanpa produk ditolak dengan pesan', (tester) async {
      await openSaleForm(tester);

      await tapSave(tester);

      expect(find.text(AppStrings.noSaleItems), findsOneWidget);
      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });

    testWidgets('jumlah 0 ditolak dengan pesan', (tester) async {
      await openSaleForm(tester);

      await addProductLine(tester, 'Nugget');
      await fillField(tester, AppStrings.saleQuantityLabel, 0, '0');
      await tapSave(tester);

      expect(find.text(AppStrings.saleLineInvalid), findsOneWidget);
      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });

    testWidgets('mengeluarkan produk dari daftar mengurangi total', (
      tester,
    ) async {
      await openSaleForm(tester);
      await addProductLine(tester, 'Nugget');
      await addProductLine(tester, 'Sosis');
      expect(find.text(formatRupiah(40000)), findsOneWidget); // 25.000 + 15.000

      await tester.tap(find.byTooltip(AppStrings.removeLine).first);
      await tester.pumpAndSettle();

      expect(find.text(formatRupiah(15000)), findsWidgets);
      expect(find.text('Nugget'), findsNothing);
    });
  });

  group('mengubah dan menghapus dari Buku Kas', () {
    /// Membuat penjualan 5 Nugget, lalu membuka barisnya di Buku Kas.
    Future<void> seedAndOpenSale(WidgetTester tester) async {
      await saleRepository.addSale(
        date: today,
        orderType: OrderType.walkIn,
        items: [
          NewTransactionItem(
            productId: nuggetId,
            quantity: 5,
            unitPrice: 25000,
          ),
        ],
      );
      useTallScreen(tester);
      await tester.pumpWidget(buildTestApp(database));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.openCashBook));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('${AppStrings.typeSale} (${AppStrings.orderTypeWalkIn})'),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('form ubah menampilkan produk dan jumlah yang tersimpan', (
      tester,
    ) async {
      await seedAndOpenSale(tester);

      expect(find.text(AppStrings.editSaleTitle), findsOneWidget);
      expect(find.text('Nugget'), findsOneWidget);
      final quantityField = tester.widget<TextField>(
        find.widgetWithText(TextField, AppStrings.saleQuantityLabel),
      );
      expect(quantityField.controller!.text, '5');
    });

    testWidgets('mengubah jumlah menyesuaikan stok dan saldo', (tester) async {
      await seedAndOpenSale(tester);
      expect(await stockOf('Nugget'), 15);

      await fillField(tester, AppStrings.saleQuantityLabel, 0, '3');
      await tapSave(tester);

      expect(await stockOf('Nugget'), 17);
      expect(find.text('+ ${formatRupiah(75000)}'), findsOneWidget);
    });

    testWidgets('mengubah jumlah melebihi stok ditolak dan data tetap', (
      tester,
    ) async {
      await seedAndOpenSale(tester);

      await fillField(tester, AppStrings.saleQuantityLabel, 0, '21');
      await tapSave(tester);

      expect(
        find.text(AppStrings.insufficientStock('Nugget', 20, 'pcs')),
        findsOneWidget,
      );
      expect(await stockOf('Nugget'), 15);
      expect(
        (await transactionRepository.getAllTransactions()).single.amount,
        125000,
      );
    });

    testWidgets('menghapus setelah konfirmasi mengembalikan stok', (
      tester,
    ) async {
      await seedAndOpenSale(tester);

      await tester.tap(find.widgetWithText(OutlinedButton, AppStrings.delete));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, AppStrings.delete));
      await tester.pumpAndSettle();

      expect(await stockOf('Nugget'), 20);
      expect(await transactionRepository.getAllTransactions(), isEmpty);
      expect(find.text(AppStrings.emptyMonth), findsOneWidget);
    });
  });

  group('jenis pesanan', () {
    Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

    bool isSelected(WidgetTester tester, String label) {
      return tester.widget<ChoiceChip>(chip(label)).selected;
    }

    Future<List<CashTransaction>> savedSales() {
      return transactionRepository.getAllTransactions();
    }

    testWidgets('dua pilihan tampil dan "datang ke toko" terpilih lebih dulu', (
      tester,
    ) async {
      await openSaleForm(tester);

      expect(find.text(AppStrings.orderTypeLabel), findsOneWidget);
      expect(isSelected(tester, AppStrings.orderTypeWalkIn), true);
      expect(isSelected(tester, AppStrings.orderTypeDelivery), false);
    });

    testWidgets('penjualan datang ke toko tersimpan dengan jenis itu', (
      tester,
    ) async {
      await openSaleForm(tester);

      await addProductLine(tester, 'Nugget');
      await tapSave(tester);

      expect((await savedSales()).single.orderType, OrderType.walkIn);
    });

    testWidgets('memilih diantar tersimpan dan tampil di Buku Kas', (
      tester,
    ) async {
      await openSaleForm(tester);

      await tester.tap(chip(AppStrings.orderTypeDelivery));
      await tester.pumpAndSettle();
      expect(isSelected(tester, AppStrings.orderTypeDelivery), true);
      expect(isSelected(tester, AppStrings.orderTypeWalkIn), false);
      await addProductLine(tester, 'Nugget');
      await tapSave(tester);

      expect((await savedSales()).single.orderType, OrderType.delivery);

      // Buku Kas menampilkan jenis pesanan di keterangan penjualan.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(AppStrings.tabHome),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.openCashBook));
      await tester.pumpAndSettle();
      expect(
        find.text('${AppStrings.typeSale} (${AppStrings.orderTypeDelivery})'),
        findsOneWidget,
      );
    });

    testWidgets(
      'form ubah menampilkan jenis pesanan yang tersimpan dan bisa diganti',
      (tester) async {
        await saleRepository.addSale(
          date: today,
          orderType: OrderType.delivery,
          items: [
            NewTransactionItem(
              productId: nuggetId,
              quantity: 1,
              unitPrice: 25000,
            ),
          ],
        );
        useTallScreen(tester);
        await tester.pumpWidget(buildTestApp(database));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.openCashBook));
        await tester.pumpAndSettle();
        await tester.tap(
          find.text('${AppStrings.typeSale} (${AppStrings.orderTypeDelivery})'),
        );
        await tester.pumpAndSettle();

        expect(isSelected(tester, AppStrings.orderTypeDelivery), true);

        await tester.tap(chip(AppStrings.orderTypeWalkIn));
        await tester.pumpAndSettle();
        await tapSave(tester);

        expect((await savedSales()).single.orderType, OrderType.walkIn);
      },
    );

    testWidgets(
      'penjualan lama tanpa jenis pesanan terbuka dengan "datang ke toko"',
      (tester) async {
        // Penjualan yang dicatat sebelum fitur ini ada: jenis pesanannya kosong.
        await transactionRepository.addTransaction(
          type: TransactionType.sale,
          date: today,
          amount: 25000,
          items: [
            NewTransactionItem(
              productId: nuggetId,
              quantity: 1,
              unitPrice: 25000,
            ),
          ],
        );
        useTallScreen(tester);
        await tester.pumpWidget(buildTestApp(database));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.openCashBook));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.typeSale));
        await tester.pumpAndSettle();

        expect(isSelected(tester, AppStrings.orderTypeWalkIn), true);
      },
    );
  });
}
