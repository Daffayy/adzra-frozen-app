import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/core/describe_transaction.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/exporters/export_table.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:frozen_food_app/data/repositories/sale_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:frozen_food_app/data/models/export_ledger.dart';
import 'package:frozen_food_app/data/models/report_models.dart';
import 'package:frozen_food_app/data/calculators/balance_calculator.dart';
import 'package:frozen_food_app/data/services/backup_service.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/fake_file_sharer.dart';

/// Membuat transaksi contoh untuk test (tanpa database).
CashTransaction makeTransaction({
  required TransactionType type,
  String note = '',
  OrderType? orderType,
}) {
  return CashTransaction(
    id: 1,
    type: type,
    date: DateTime(2026, 10, 17),
    amount: 1000,
    note: note,
    orderType: orderType,
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('describeTransaction', () {
    test('penjualan datang ke toko', () {
      final sale = makeTransaction(
        type: TransactionType.sale,
        orderType: OrderType.walkIn,
      );

      expect(describeTransaction(sale), 'Penjualan (Datang ke toko)');
    });

    test('penjualan diantar', () {
      final sale = makeTransaction(
        type: TransactionType.sale,
        orderType: OrderType.delivery,
      );

      expect(describeTransaction(sale), 'Penjualan (Diantar (delivery))');
    });

    test('penjualan lama tanpa jenis pesanan tetap tertulis "Penjualan"', () {
      final sale = makeTransaction(type: TransactionType.sale);

      expect(describeTransaction(sale), AppStrings.typeSale);
    });

    test('keterangan yang diisi lebih diutamakan', () {
      final sale = makeTransaction(
        type: TransactionType.sale,
        note: 'Pesanan Bu Rina',
        orderType: OrderType.delivery,
      );

      expect(describeTransaction(sale), 'Pesanan Bu Rina');
    });

    test('uang keluar dan tambah modal tidak menampilkan jenis pesanan', () {
      expect(
        describeTransaction(makeTransaction(type: TransactionType.expense)),
        AppStrings.typeExpense,
      );
      expect(
        describeTransaction(makeTransaction(type: TransactionType.capital)),
        AppStrings.typeCapital,
      );
    });
  });

  group('SaleRepository menyimpan jenis pesanan', () {
    late AppDatabase database;
    late SaleRepository saleRepository;
    late TransactionRepository transactionRepository;
    late int productId;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      saleRepository = SaleRepository(database);
      transactionRepository = TransactionRepository(database);
      productId = await ProductRepository(database)
          .addProduct(name: 'Nugget', unit: 'pcs', sellPrice: 25000, stock: 20);
    });

    tearDown(() async {
      await database.close();
    });

    NewTransactionItem item() {
      return NewTransactionItem(
        productId: productId,
        quantity: 1,
        unitPrice: 25000,
      );
    }

    test('penjualan baru menyimpan jenis pesanan yang dipilih', () async {
      await saleRepository.addSale(
        date: DateTime(2026, 10, 17),
        orderType: OrderType.delivery,
        items: [item()],
      );
      await saleRepository.addSale(
        date: DateTime(2026, 10, 17),
        orderType: OrderType.walkIn,
        items: [item()],
      );

      final sales = await transactionRepository.getAllTransactions();

      expect(sales.map((sale) => sale.orderType), [
        OrderType.delivery,
        OrderType.walkIn,
      ]);
    });

    test('mengubah penjualan bisa mengganti jenis pesanan', () async {
      final id = await saleRepository.addSale(
        date: DateTime(2026, 10, 17),
        orderType: OrderType.walkIn,
        items: [item()],
      );

      await saleRepository.updateSale(
        id: id,
        date: DateTime(2026, 10, 17),
        orderType: OrderType.delivery,
        items: [item()],
      );

      final sale = (await transactionRepository.getAllTransactions()).single;
      expect(sale.orderType, OrderType.delivery);
    });

    test('transaksi selain penjualan tidak punya jenis pesanan', () async {
      await transactionRepository.addTransaction(
        type: TransactionType.expense,
        date: DateTime(2026, 10, 17),
        amount: 1000,
      );

      final saved = (await transactionRepository.getAllTransactions()).single;
      expect(saved.orderType, isNull);
    });

    test('ekspor menuliskan jenis pesanan di keterangan', () async {
      await saleRepository.addSale(
        date: DateTime(2026, 10, 17),
        orderType: OrderType.delivery,
        items: [item()],
      );
      final transactions = await transactionRepository.getAllTransactions();
      final ledger = ExportLedger(
        period: ReportPeriod.forDate(
          ReportPeriodType.daily,
          DateTime(2026, 10, 17),
        ),
        openingBalance: 0,
        rows: BalanceCalculator.buildLedgerRows(
          openingBalance: 0,
          transactions: transactions,
        ),
        totalMoneyIn: 25000,
        totalMoneyOut: 0,
        closingBalance: 25000,
      );

      final rows = ExportTable.buildRows(ledger);

      expect(rows[1].description, 'Penjualan (Diantar (delivery))');
    });
  });

  group('migrasi database versi 1 ke versi 2', () {
    late Directory workDirectory;
    late String databasePath;

    setUp(() {
      workDirectory = Directory.systemTemp.createTempSync('buku_kas_migrasi');
      databasePath = '${workDirectory.path}/frozen_food.sqlite';
    });

    tearDown(() {
      workDirectory.deleteSync(recursive: true);
    });

    AppDatabase open(String path) => AppDatabase(NativeDatabase(File(path)));

    /// Membuat file database "versi 1": belum punya kolom jenis pesanan,
    /// tetapi sudah berisi satu produk dan satu penjualan.
    Future<void> createVersion1File(String path) async {
      final database = open(path);
      final productId = await ProductRepository(database)
          .addProduct(name: 'Nugget', unit: 'pcs', sellPrice: 25000, stock: 18);
      await SaleRepository(database).addSale(
        date: DateTime(2026, 10, 17),
        orderType: OrderType.walkIn,
        items: [
          NewTransactionItem(
            productId: productId,
            quantity: 2,
            unitPrice: 25000,
          ),
        ],
      );
      await database.customStatement(
        'ALTER TABLE cash_transactions DROP COLUMN order_type',
      );
      await database.customStatement('PRAGMA user_version = 1');
      await database.close();
    }

    test('data lama tetap ada dan kolom baru terisi kosong', () async {
      await createVersion1File(databasePath);

      final upgraded = open(databasePath);
      addTearDown(upgraded.close);
      final sale = (await TransactionRepository(
        upgraded,
      ).getAllTransactions()).single;
      final product = (await ProductRepository(
        upgraded,
      ).getAllProducts()).single;

      expect(sale.amount, 50000);
      expect(sale.orderType, isNull);
      expect(product.stock, 16); // 18 dikurangi 2 yang terjual
      // Nomor versi file ikut naik.
      final version = await upgraded.customSelect('PRAGMA user_version').get();
      expect(version.single.data.values.first, 2);
    });

    test('penjualan lama bisa diubah dan diberi jenis pesanan', () async {
      await createVersion1File(databasePath);

      final upgraded = open(databasePath);
      addTearDown(upgraded.close);
      final transactions = TransactionRepository(upgraded);
      final sale = (await transactions.getAllTransactions()).single;
      final lines = await transactions.getLinesOfTransaction(sale.id);
      await SaleRepository(upgraded).updateSale(
        id: sale.id,
        date: sale.date,
        orderType: OrderType.delivery,
        items: [
          NewTransactionItem(
            productId: lines.single.product.id,
            quantity: lines.single.item.quantity,
            unitPrice: lines.single.item.unitPrice,
          ),
        ],
      );

      final changed = (await transactions.getAllTransactions()).single;
      expect(changed.orderType, OrderType.delivery);
    });

    test('file backup versi 1 bisa dipulihkan ke aplikasi versi 2', () async {
      final backupPath = '${workDirectory.path}/backup_lama.sqlite';
      await createVersion1File(backupPath);

      final current = open(databasePath);
      final service = BackupService(
        database: current,
        resolveDatabasePath: () async => databasePath,
        resolveTempDirectory: () async => workDirectory,
        fileSharer: FakeFileSharer(),
      );
      await service.restoreFrom(backupPath);

      final restored = open(databasePath);
      addTearDown(restored.close);
      final sale = (await TransactionRepository(
        restored,
      ).getAllTransactions()).single;
      expect(sale.amount, 50000);
      expect(sale.orderType, isNull);
      final version = await restored.customSelect('PRAGMA user_version').get();
      expect(version.single.data.values.first, 2);
    });
  });
}
