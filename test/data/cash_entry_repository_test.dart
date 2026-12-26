import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/cash_entry_repository.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:frozen_food_app/data/repositories/sale_repository.dart';
import 'package:frozen_food_app/data/repositories/stock_adjuster.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';

void main() {
  late AppDatabase database;
  late ProductRepository productRepository;
  late TransactionRepository transactionRepository;
  late CashEntryRepository entryRepository;

  late int nuggetId;
  late int sosisId;

  final date = DateTime(2026, 10, 17);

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
    sosisId = await productRepository.addProduct(
      name: 'Sosis',
      unit: 'pack',
      sellPrice: 15000,
      stock: 10,
    );
  });

  tearDown(() async {
    await database.close();
  });

  Future<int> stockOf(int productId) async {
    final products = await productRepository.getAllProducts();
    return products.firstWhere((product) => product.id == productId).stock;
  }

  group('uang keluar atau tambah modal tanpa pembelian stok', () {
    test('menyimpan, mengubah, lalu menghapus', () async {
      final id = await entryRepository.addEntry(
        type: TransactionType.expense,
        date: date,
        amount: 142000,
        note: 'Listrik',
      );

      await entryRepository.updateEntry(
        id: id,
        date: DateTime(2026, 10, 18),
        amount: 150000,
        note: 'Listrik bulan ini',
      );
      final updated = (await transactionRepository.getAllTransactions()).single;
      expect(updated.type, TransactionType.expense);
      expect(updated.date, DateTime(2026, 10, 18));
      expect(updated.amount, 150000);
      expect(updated.note, 'Listrik bulan ini');

      await entryRepository.deleteEntry(id);
      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });

    test('tambah modal tersimpan sebagai tambah modal', () async {
      await entryRepository.addEntry(
        type: TransactionType.capital,
        date: date,
        amount: 4000000,
      );

      final saved = (await transactionRepository.getAllTransactions()).single;
      expect(saved.type, TransactionType.capital);
    });

    test('stok tidak berubah', () async {
      await entryRepository.addEntry(
        type: TransactionType.expense,
        date: date,
        amount: 1000,
      );

      expect(await stockOf(nuggetId), 5);
    });
  });

  group('pembelian dari supplier', () {
    test('menambah stok dan menyimpan rincian produk', () async {
      final id = await entryRepository.addEntry(
        type: TransactionType.expense,
        date: date,
        amount: 1000000,
        note: 'NSS',
        purchase: StockPurchase(productId: nuggetId, quantity: 20),
      );

      expect(await stockOf(nuggetId), 25);
      final line = await entryRepository.getPurchaseLine(id);
      expect(line!.product.name, 'Nugget');
      expect(line.item.quantity, 20);
      expect(line.item.unitPrice, 50000); // 1.000.000 / 20
    });

    test('tanpa pembelian stok, getPurchaseLine kosong', () async {
      final id = await entryRepository.addEntry(
        type: TransactionType.expense,
        date: date,
        amount: 1000,
      );

      expect(await entryRepository.getPurchaseLine(id), isNull);
    });

    test('tambah modal tidak boleh punya pembelian stok', () async {
      await expectLater(
        entryRepository.addEntry(
          type: TransactionType.capital,
          date: date,
          amount: 1000,
          purchase: StockPurchase(productId: nuggetId, quantity: 1),
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(await stockOf(nuggetId), 5);
    });

    test('menolak nominal 0, jumlah 0, dan penjualan', () async {
      await expectLater(
        entryRepository.addEntry(
          type: TransactionType.expense,
          date: date,
          amount: 0,
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        entryRepository.addEntry(
          type: TransactionType.expense,
          date: date,
          amount: 1000,
          purchase: StockPurchase(productId: nuggetId, quantity: 0),
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        entryRepository.addEntry(
          type: TransactionType.sale,
          date: date,
          amount: 1000,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('produk tidak ditemukan: semuanya dibatalkan', () async {
      await expectLater(
        entryRepository.addEntry(
          type: TransactionType.expense,
          date: date,
          amount: 1000,
          purchase: const StockPurchase(productId: 999, quantity: 1),
        ),
        throwsA(anything),
      );

      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });
  });

  group('mengubah pembelian stok', () {
    Future<int> buyNugget20() {
      return entryRepository.addEntry(
        type: TransactionType.expense,
        date: date,
        amount: 1000000,
        purchase: StockPurchase(productId: nuggetId, quantity: 20),
      );
    }

    test('mengubah jumlah menyesuaikan selisih stok', () async {
      final id = await buyNugget20(); // stok 25

      await entryRepository.updateEntry(
        id: id,
        date: date,
        amount: 600000,
        note: 'NSS',
        purchase: StockPurchase(productId: nuggetId, quantity: 12),
      );

      expect(await stockOf(nuggetId), 17); // 5 + 12
      expect((await entryRepository.getPurchaseLine(id))!.item.quantity, 12);
    });

    test('mengganti produk: stok lama turun, stok baru naik', () async {
      final id = await buyNugget20();

      await entryRepository.updateEntry(
        id: id,
        date: date,
        amount: 300000,
        note: '',
        purchase: StockPurchase(productId: sosisId, quantity: 5),
      );

      expect(await stockOf(nuggetId), 5);
      expect(await stockOf(sosisId), 15);
    });

    test(
      'menghapus pembelian stok dari transaksi mengembalikan stok',
      () async {
        final id = await buyNugget20();

        await entryRepository.updateEntry(
          id: id,
          date: date,
          amount: 1000000,
          note: '',
        );

        expect(await stockOf(nuggetId), 5);
        expect(await entryRepository.getPurchaseLine(id), isNull);
      },
    );

    test(
      'menaikkan jumlah tetap boleh walau sebagian barang sudah terjual',
      () async {
        final id = await buyNugget20(); // stok 25
        await SaleRepository(database).addSale(
          date: date,
          orderType: OrderType.walkIn,
          items: [
            NewTransactionItem(
              productId: nuggetId,
              quantity: 24,
              unitPrice: 25000,
            ),
          ],
        ); // stok 1

        await entryRepository.updateEntry(
          id: id,
          date: date,
          amount: 1500000,
          note: '',
          purchase: StockPurchase(productId: nuggetId, quantity: 30),
        );

        expect(await stockOf(nuggetId), 11); // 1 + selisih 10
      },
    );

    test(
      'menurunkan jumlah melebihi stok yang tersisa ditolak dan data tetap',
      () async {
        final id = await buyNugget20(); // stok 25
        await SaleRepository(database).addSale(
          date: date,
          orderType: OrderType.walkIn,
          items: [
            NewTransactionItem(
              productId: nuggetId,
              quantity: 24,
              unitPrice: 25000,
            ),
          ],
        ); // stok 1

        await expectLater(
          entryRepository.updateEntry(
            id: id,
            date: date,
            amount: 100000,
            note: '',
            purchase: StockPurchase(productId: nuggetId, quantity: 10),
          ),
          throwsA(isA<InsufficientStockException>()),
        );

        expect(await stockOf(nuggetId), 1);
        final saved = (await transactionRepository.getAllTransactions())
            .firstWhere((t) => t.id == id);
        expect(saved.amount, 1000000);
        expect((await entryRepository.getPurchaseLine(id))!.item.quantity, 20);
      },
    );
  });

  group('menghapus pembelian stok', () {
    test('stok dikurangi kembali', () async {
      final id = await entryRepository.addEntry(
        type: TransactionType.expense,
        date: date,
        amount: 1000000,
        purchase: StockPurchase(productId: nuggetId, quantity: 20),
      );

      await entryRepository.deleteEntry(id);

      expect(await stockOf(nuggetId), 5);
      expect(await transactionRepository.getAllTransactions(), isEmpty);
    });

    test('ditolak kalau barangnya sudah terjual, data tetap utuh', () async {
      final id = await entryRepository.addEntry(
        type: TransactionType.expense,
        date: date,
        amount: 1000000,
        purchase: StockPurchase(productId: nuggetId, quantity: 20),
      ); // stok 25
      await SaleRepository(database).addSale(
        date: date,
        orderType: OrderType.walkIn,
        items: [
          NewTransactionItem(
            productId: nuggetId,
            quantity: 10,
            unitPrice: 25000,
          ),
        ],
      ); // stok 15

      await expectLater(
        entryRepository.deleteEntry(id),
        throwsA(isA<InsufficientStockException>()),
      );

      expect(await stockOf(nuggetId), 15);
      expect(await transactionRepository.getAllTransactions(), hasLength(2));
    });
  });

  group('penjualan tidak boleh lewat repository ini', () {
    test('mengubah atau menghapus penjualan ditolak', () async {
      final saleId = await SaleRepository(database).addSale(
        date: date,
        orderType: OrderType.walkIn,
        items: [
          NewTransactionItem(
            productId: nuggetId,
            quantity: 2,
            unitPrice: 25000,
          ),
        ],
      );

      await expectLater(
        entryRepository.deleteEntry(saleId),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        entryRepository.updateEntry(
          id: saleId,
          date: date,
          amount: 1,
          note: '',
        ),
        throwsA(isA<StateError>()),
      );
      expect(await stockOf(nuggetId), 3);
    });
  });
}
