import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:frozen_food_app/data/repositories/sale_repository.dart';
import 'package:frozen_food_app/data/repositories/stock_adjuster.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';

void main() {
  late AppDatabase database;
  late ProductRepository productRepository;
  late TransactionRepository transactionRepository;
  late SaleRepository saleRepository;

  late int nuggetId;
  late int sosisId;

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

  /// Membaca stok satu produk dari database.
  Future<int> stockOf(int productId) async {
    final products = await productRepository.getAllProducts();
    return products.firstWhere((product) => product.id == productId).stock;
  }

  NewTransactionItem item(int productId, int quantity, int price) {
    return NewTransactionItem(
      productId: productId,
      quantity: quantity,
      unitPrice: price,
    );
  }

  group('addSale', () {
    test(
      'menjual 3 produk sekaligus: total benar dan stok berkurang',
      () async {
        final id = await saleRepository.addSale(
          date: DateTime(2026, 10, 11),
          orderType: OrderType.walkIn,
          items: [item(nuggetId, 2, 25000), item(sosisId, 3, 15000)],
        );

        final sale = (await transactionRepository.getAllTransactions()).single;
        expect(sale.id, id);
        expect(sale.type, TransactionType.sale);
        expect(sale.amount, 2 * 25000 + 3 * 15000);
        expect(await stockOf(nuggetId), 18);
        expect(await stockOf(sosisId), 7);
      },
    );

    test('memakai harga yang diubah, bukan harga default produk', () async {
      final id = await saleRepository.addSale(
        date: DateTime(2026, 10, 11),
        orderType: OrderType.walkIn,
        items: [item(nuggetId, 2, 20000)],
      );

      final lines = await transactionRepository.getLinesOfTransaction(id);
      expect(lines.single.item.unitPrice, 20000);
      expect(lines.single.product.name, 'Nugget');
      expect(
        (await transactionRepository.getAllTransactions()).single.amount,
        40000,
      );
    });

    test('boleh menjual semua stok sampai 0', () async {
      await saleRepository.addSale(
        date: DateTime(2026, 10, 11),
        orderType: OrderType.walkIn,
        items: [item(nuggetId, 20, 25000)],
      );

      expect(await stockOf(nuggetId), 0);
    });

    test('menolak penjualan kalau stok kurang dan tidak mengubah apa pun', () async {
      await expectLater(
        saleRepository.addSale(
          date: DateTime(2026, 10, 11),
          orderType: OrderType.walkIn,
          // Produk pertama cukup, produk kedua kurang. Semua harus dibatalkan.
          items: [item(nuggetId, 2, 25000), item(sosisId, 11, 15000)],
        ),
        throwsA(
          isA<InsufficientStockException>()
              .having((e) => e.productName, 'productName', 'Sosis')
              .having((e) => e.availableStock, 'availableStock', 10),
        ),
      );

      expect(await transactionRepository.getAllTransactions(), isEmpty);
      expect(await stockOf(nuggetId), 20);
      expect(await stockOf(sosisId), 10);
    });

    test(
      'produk yang sama dua kali diperiksa dengan jumlah gabungan',
      () async {
        await expectLater(
          saleRepository.addSale(
            date: DateTime(2026, 10, 11),
            orderType: OrderType.walkIn,
            items: [item(nuggetId, 12, 25000), item(nuggetId, 12, 25000)],
          ),
          throwsA(isA<InsufficientStockException>()),
        );

        expect(await stockOf(nuggetId), 20);
      },
    );

    test('menolak daftar kosong, jumlah 0, dan harga 0', () async {
      await expectLater(
        saleRepository.addSale(
          date: DateTime(2026, 10, 11),
          orderType: OrderType.walkIn,
          items: [],
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        saleRepository.addSale(
          date: DateTime(2026, 10, 11),
          orderType: OrderType.walkIn,
          items: [item(nuggetId, 0, 25000)],
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        saleRepository.addSale(
          date: DateTime(2026, 10, 11),
          orderType: OrderType.walkIn,
          items: [item(nuggetId, 1, 0)],
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('updateSale', () {
    test('stok lama dikembalikan lalu stok baru dikurangi', () async {
      final id = await saleRepository.addSale(
        date: DateTime(2026, 10, 11),
        orderType: OrderType.walkIn,
        items: [item(nuggetId, 5, 25000)],
      );
      expect(await stockOf(nuggetId), 15);

      await saleRepository.updateSale(
        id: id,
        date: DateTime(2026, 10, 12),
        orderType: OrderType.walkIn,
        items: [item(nuggetId, 3, 24000), item(sosisId, 1, 15000)],
      );

      expect(await stockOf(nuggetId), 17);
      expect(await stockOf(sosisId), 9);
      final sale = (await transactionRepository.getAllTransactions()).single;
      expect(sale.amount, 3 * 24000 + 15000);
      expect(sale.date, DateTime(2026, 10, 12));
      expect(
        await transactionRepository.getLinesOfTransaction(id),
        hasLength(2),
      );
    });

    test(
      'menaikkan jumlah sampai batas stok yang dikembalikan diperbolehkan',
      () async {
        final id = await saleRepository.addSale(
          date: DateTime(2026, 10, 11),
          orderType: OrderType.walkIn,
          items: [item(nuggetId, 15, 25000)],
        );
        // Sisa stok 5. Setelah stok lama (15) dikembalikan, tersedia 20.
        await saleRepository.updateSale(
          id: id,
          date: DateTime(2026, 10, 11),
          orderType: OrderType.walkIn,
          items: [item(nuggetId, 20, 25000)],
        );

        expect(await stockOf(nuggetId), 0);
      },
    );

    test(
      'gagal karena stok kurang: penjualan dan stok kembali seperti semula',
      () async {
        final id = await saleRepository.addSale(
          date: DateTime(2026, 10, 11),
          orderType: OrderType.walkIn,
          items: [item(nuggetId, 5, 25000)],
        );

        await expectLater(
          saleRepository.updateSale(
            id: id,
            date: DateTime(2026, 10, 12),
            orderType: OrderType.walkIn,
            items: [item(nuggetId, 21, 25000)],
          ),
          throwsA(isA<InsufficientStockException>()),
        );

        expect(await stockOf(nuggetId), 15);
        final sale = (await transactionRepository.getAllTransactions()).single;
        expect(sale.amount, 5 * 25000);
        expect(sale.date, DateTime(2026, 10, 11));
        expect(
          await transactionRepository.getLinesOfTransaction(id),
          hasLength(1),
        );
      },
    );
  });

  group('deleteSale', () {
    test('menghapus penjualan dan mengembalikan stok', () async {
      final id = await saleRepository.addSale(
        date: DateTime(2026, 10, 11),
        orderType: OrderType.walkIn,
        items: [item(nuggetId, 2, 25000), item(sosisId, 3, 15000)],
      );

      await saleRepository.deleteSale(id);

      expect(await transactionRepository.getAllTransactions(), isEmpty);
      expect(await stockOf(nuggetId), 20);
      expect(await stockOf(sosisId), 10);
    });

    test('menolak menghapus transaksi yang bukan penjualan', () async {
      final expenseId = await transactionRepository.addTransaction(
        type: TransactionType.expense,
        date: DateTime(2026, 10, 11),
        amount: 1000,
      );

      await expectLater(
        saleRepository.deleteSale(expenseId),
        throwsA(isA<StateError>()),
      );
      expect(await transactionRepository.getAllTransactions(), hasLength(1));
    });
  });
}
