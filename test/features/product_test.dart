import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/core/formatters.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_app.dart';

void main() {
  late AppDatabase database;
  late ProductRepository productRepository;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    productRepository = ProductRepository(database);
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

  /// Membuka tab Lainnya, lalu layar Daftar Produk.
  Future<void> openProductList(WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(AppStrings.tabMore),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.productMenu));
    await tester.pumpAndSettle();
  }

  /// Mengisi produk contoh: Nugget (stok 20) di database.
  Future<int> seedNugget() {
    return productRepository.addProduct(
      name: 'Nugget',
      unit: 'pcs',
      sellPrice: 25000,
      stock: 20,
    );
  }

  testWidgets('daftar kosong menampilkan pesan ramah', (tester) async {
    await openProductList(tester);

    expect(find.text(AppStrings.emptyProducts), findsOneWidget);
  });

  testWidgets('daftar menampilkan nama, stok, dan harga', (tester) async {
    await seedNugget();
    await openProductList(tester);

    expect(find.text('Nugget'), findsOneWidget);
    expect(find.text('${AppStrings.stockText}: 20 pcs'), findsOneWidget);
    expect(find.text(formatRupiah(25000)), findsOneWidget);
  });

  testWidgets('menambah produk baru', (tester) async {
    await openProductList(tester);

    await tester.tap(find.text(AppStrings.addProduct));
    await tester.pumpAndSettle();
    await tester.enterText(field(AppStrings.productNameLabel), 'Sosis');
    await tester.enterText(field(AppStrings.productPriceLabel), '15000');
    await tester.enterText(field(AppStrings.initialStockLabel), '10');
    await tapButton(tester, find.text(AppStrings.save));

    // Kembali ke daftar, produk baru tampil.
    expect(find.text('Sosis'), findsOneWidget);
    expect(find.text('${AppStrings.stockText}: 10 pcs'), findsOneWidget);
    final saved = (await productRepository.getAllProducts()).single;
    expect(saved.unit, 'pcs'); // satuan bawaan
    expect(saved.sellPrice, 15000);
  });

  testWidgets('stok awal dikosongkan dianggap 0', (tester) async {
    await openProductList(tester);

    await tester.tap(find.text(AppStrings.addProduct));
    await tester.pumpAndSettle();
    await tester.enterText(field(AppStrings.productNameLabel), 'Sosis');
    await tester.enterText(field(AppStrings.productPriceLabel), '15000');
    await tapButton(tester, find.text(AppStrings.save));

    expect((await productRepository.getAllProducts()).single.stock, 0);
  });

  testWidgets('isian yang salah ditolak dengan pesan', (tester) async {
    await openProductList(tester);

    await tester.tap(find.text(AppStrings.addProduct));
    await tester.pumpAndSettle();
    await tester.enterText(field(AppStrings.productUnitLabel), '');
    await tapButton(tester, find.text(AppStrings.save));

    expect(find.text(AppStrings.nameInvalid), findsOneWidget);
    expect(find.text(AppStrings.unitInvalid), findsOneWidget);
    expect(find.text(AppStrings.priceInvalid), findsOneWidget);
    expect(await productRepository.getAllProducts(), isEmpty);
  });

  testWidgets('mengubah produk termasuk koreksi stok', (tester) async {
    await seedNugget();
    await openProductList(tester);

    await tester.tap(find.text('Nugget'));
    await tester.pumpAndSettle();
    await tester.enterText(field(AppStrings.productPriceLabel), '27000');
    await tester.enterText(field(AppStrings.currentStockLabel), '18');
    await tapButton(tester, find.text(AppStrings.save));

    expect(find.text(formatRupiah(27000)), findsOneWidget);
    expect(find.text('${AppStrings.stockText}: 18 pcs'), findsOneWidget);
  });

  testWidgets('menonaktifkan lalu mengaktifkan kembali produk', (tester) async {
    await seedNugget();
    await openProductList(tester);

    await tester.tap(find.text('Nugget'));
    await tester.pumpAndSettle();
    await tapButton(tester, find.text(AppStrings.deactivateProduct));

    expect(find.text(AppStrings.inactiveLabel), findsOneWidget);
    expect((await productRepository.getAllProducts()).single.isActive, false);

    await tester.tap(find.text('Nugget'));
    await tester.pumpAndSettle();
    await tapButton(tester, find.text(AppStrings.activateProduct));

    expect(find.text(AppStrings.inactiveLabel), findsNothing);
    expect((await productRepository.getAllProducts()).single.isActive, true);
  });
}
