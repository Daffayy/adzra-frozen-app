import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/period_balance_repository.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';

void main() {
  late AppDatabase database;
  late ProductRepository productRepository;
  late TransactionRepository transactionRepository;
  late PeriodBalanceRepository periodBalanceRepository;

  setUp(() {
    // Database di memori: kosong untuk setiap test dan hilang setelah selesai.
    database = AppDatabase(NativeDatabase.memory());
    productRepository = ProductRepository(database);
    transactionRepository = TransactionRepository(database);
    periodBalanceRepository = PeriodBalanceRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('ProductRepository', () {
    test('menyimpan dan membaca produk, urut menurut nama', () async {
      await productRepository.addProduct(
        name: 'Sosis',
        unit: 'pack',
        sellPrice: 15000,
        stock: 10,
      );
      await productRepository.addProduct(
        name: 'Nugget',
        unit: 'pcs',
        sellPrice: 25000,
      );

      final products = await productRepository.getAllProducts();

      expect(products.map((p) => p.name), ['Nugget', 'Sosis']);
      expect(products[0].stock, 0); // stok awal bawaan
      expect(products[0].isActive, true); // aktif bawaan
      expect(products[1].sellPrice, 15000);
    });
  });

  group('ProductRepository: ubah dan nonaktifkan', () {
    test('mengubah semua data produk termasuk stok', () async {
      final id = await productRepository.addProduct(
        name: 'Nugget',
        unit: 'pcs',
        sellPrice: 25000,
        stock: 5,
      );

      await productRepository.updateProduct(
        id: id,
        name: 'Nugget Ayam',
        unit: 'pack',
        sellPrice: 27000,
        stock: 12,
      );

      final product = (await productRepository.getAllProducts()).single;
      expect(product.name, 'Nugget Ayam');
      expect(product.unit, 'pack');
      expect(product.sellPrice, 27000);
      expect(product.stock, 12);
    });

    test('menonaktifkan lalu mengaktifkan kembali produk', () async {
      final id = await productRepository.addProduct(
        name: 'Nugget',
        unit: 'pcs',
        sellPrice: 25000,
      );

      await productRepository.setProductActive(id: id, isActive: false);
      expect((await productRepository.getAllProducts()).single.isActive, false);

      await productRepository.setProductActive(id: id, isActive: true);
      expect((await productRepository.getAllProducts()).single.isActive, true);
    });
  });

  group('TransactionRepository', () {
    test('menyimpan transaksi tanpa rincian', () async {
      await transactionRepository.addTransaction(
        type: TransactionType.expense,
        date: DateTime(2026, 10, 17),
        amount: 142000,
        note: 'Listrik',
      );

      final transactions = await transactionRepository.getAllTransactions();

      expect(transactions.length, 1);
      expect(transactions.first.type, TransactionType.expense);
      expect(transactions.first.amount, 142000);
      expect(transactions.first.note, 'Listrik');
    });

    test('menyimpan penjualan beserta rincian produknya', () async {
      final productId = await productRepository.addProduct(
        name: 'Nugget',
        unit: 'pcs',
        sellPrice: 25000,
        stock: 20,
      );

      final transactionId = await transactionRepository.addTransaction(
        type: TransactionType.sale,
        date: DateTime(2026, 10, 11),
        amount: 50000,
        items: [
          NewTransactionItem(
            productId: productId,
            quantity: 2,
            unitPrice: 25000,
          ),
        ],
      );

      final items = await transactionRepository.getItemsOfTransaction(
        transactionId,
      );
      expect(items.length, 1);
      expect(items.first.productId, productId);
      expect(items.first.quantity, 2);
      expect(items.first.unitPrice, 25000);
    });

    test('transaksi diurutkan dari tanggal paling lama', () async {
      await transactionRepository.addTransaction(
        type: TransactionType.capital,
        date: DateTime(2026, 12, 6),
        amount: 4000000,
        note: 'Tambah modal',
      );
      await transactionRepository.addTransaction(
        type: TransactionType.expense,
        date: DateTime(2026, 10, 17),
        amount: 142000,
        note: 'Listrik',
      );

      final transactions = await transactionRepository.getAllTransactions();

      expect(transactions.map((t) => t.note), ['Listrik', 'Tambah modal']);
    });

    test('semuanya dibatalkan kalau rincian gagal disimpan', () async {
      // Produk dengan id 999 tidak ada, jadi penyimpanan rincian harus gagal.
      await expectLater(
        transactionRepository.addTransaction(
          type: TransactionType.sale,
          date: DateTime(2026, 10, 11),
          amount: 50000,
          items: const [
            NewTransactionItem(productId: 999, quantity: 1, unitPrice: 50000),
          ],
        ),
        throwsA(anything),
      );

      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });
  });

  group('TransactionRepository: saran keterangan', () {
    test(
      'saran keterangan: tanpa duplikat, terbaru dulu, sesuai jenis',
      () async {
        Future<void> add(TransactionType type, String note) {
          return transactionRepository.addTransaction(
            type: type,
            date: DateTime(2026, 10, 1),
            amount: 1000,
            note: note,
          );
        }

        await add(TransactionType.expense, 'Listrik');
        await add(TransactionType.expense, 'NSS');
        await add(TransactionType.expense, '');
        await add(TransactionType.capital, 'Tambah modal');
        await add(TransactionType.expense, 'listrik');

        final notes = await transactionRepository.getRecentNotes(
          TransactionType.expense,
        );

        expect(notes, ['listrik', 'NSS']);
      },
    );
  });

  group('PeriodBalanceRepository', () {
    test('hasilnya null kalau saldo awal belum diisi', () async {
      final balance = await periodBalanceRepository.getOpeningBalance(
        year: 2026,
        month: 10,
      );

      expect(balance, isNull);
    });

    test('menyimpan lalu mengganti saldo awal bulan yang sama', () async {
      await periodBalanceRepository.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 5097000,
      );
      await periodBalanceRepository.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 5100000,
      );

      expect(
        await periodBalanceRepository.getOpeningBalance(year: 2026, month: 10),
        5100000,
      );
      // Bulan lain tidak ikut berubah.
      expect(
        await periodBalanceRepository.getOpeningBalance(year: 2026, month: 11),
        isNull,
      );
    });
  });
}
