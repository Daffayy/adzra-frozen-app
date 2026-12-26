import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/period_balance_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:frozen_food_app/data/services/cash_book_service.dart';

void main() {
  late AppDatabase database;
  late TransactionRepository transactionRepository;
  late PeriodBalanceRepository periodBalanceRepository;
  late CashBookService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    transactionRepository = TransactionRepository(database);
    periodBalanceRepository = PeriodBalanceRepository(database);
    service = CashBookService(
      transactionRepository: transactionRepository,
      periodBalanceRepository: periodBalanceRepository,
    );
  });

  tearDown(() async {
    await database.close();
  });

  /// Mencatat satu transaksi contoh.
  Future<void> addTransaction(TransactionType type, DateTime date, int amount) {
    return transactionRepository.addTransaction(
      type: type,
      date: date,
      amount: amount,
    );
  }

  test('bulan kosong tanpa saldo awal: semuanya 0', () async {
    final month = await service.getMonth(year: 2026, month: 10);

    expect(month.openingBalance, 0);
    expect(month.isOpeningBalanceSet, false);
    expect(month.rows, isEmpty);
    expect(month.closingBalance, 0);
  });

  test(
    'memakai saldo awal yang diisi owner dan menghitung saldo akhir',
    () async {
      await service.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 5097000,
      );
      await addTransaction(
        TransactionType.sale,
        DateTime(2026, 10, 11),
        501000,
      );
      await addTransaction(
        TransactionType.expense,
        DateTime(2026, 10, 17),
        142000,
      );

      final month = await service.getMonth(year: 2026, month: 10);

      expect(month.isOpeningBalanceSet, true);
      expect(month.openingBalance, 5097000);
      expect(month.totalMoneyIn, 501000);
      expect(month.totalMoneyOut, 142000);
      expect(month.closingBalance, 5456000);
      expect(month.rows.map((row) => row.balance), [5598000, 5456000]);
    },
  );

  test('hanya memuat transaksi di bulan yang diminta', () async {
    await addTransaction(TransactionType.sale, DateTime(2026, 9, 30), 100000);
    await addTransaction(TransactionType.sale, DateTime(2026, 10, 1), 200000);
    await addTransaction(TransactionType.sale, DateTime(2026, 11, 1), 400000);

    final month = await service.getMonth(year: 2026, month: 10);

    expect(month.rows.length, 1);
    expect(month.totalMoneyIn, 200000);
  });

  test('saldo awal bulan baru otomatis dari saldo akhir bulan lalu', () async {
    await service.setOpeningBalance(
      year: 2026,
      month: 10,
      openingBalance: 1000000,
    );
    await addTransaction(TransactionType.sale, DateTime(2026, 10, 5), 500000);
    await addTransaction(
      TransactionType.expense,
      DateTime(2026, 10, 6),
      200000,
    );

    final november = await service.getMonth(year: 2026, month: 11);

    expect(november.isOpeningBalanceSet, false);
    expect(november.openingBalance, 1300000);
  });

  test('saldo otomatis berlanjut melewati bulan yang kosong', () async {
    await service.setOpeningBalance(
      year: 2026,
      month: 11,
      openingBalance: 1000000,
    );
    await addTransaction(TransactionType.sale, DateTime(2026, 11, 5), 500000);
    // Desember kosong. Januari tahun berikutnya harus tetap ikut hitungan.
    await addTransaction(TransactionType.expense, DateTime(2027, 1, 5), 100000);

    final january = await service.getMonth(year: 2027, month: 1);
    final february = await service.getMonth(year: 2027, month: 2);

    expect(january.openingBalance, 1500000);
    expect(february.openingBalance, 1400000);
  });

  test('saldo awal yang diubah owner menggantikan nilai otomatis', () async {
    await service.setOpeningBalance(
      year: 2026,
      month: 10,
      openingBalance: 1000000,
    );
    await service.setOpeningBalance(
      year: 2026,
      month: 11,
      openingBalance: 9000000,
    );

    final november = await service.getMonth(year: 2026, month: 11);

    expect(november.isOpeningBalanceSet, true);
    expect(november.openingBalance, 9000000);
  });

  test(
    'mengubah saldo awal bulan lalu ikut mengubah saldo otomatis bulan ini',
    () async {
      await service.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 1000000,
      );
      await addTransaction(TransactionType.sale, DateTime(2026, 10, 5), 500000);

      await service.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 2000000,
      );
      final november = await service.getMonth(year: 2026, month: 11);

      expect(november.openingBalance, 2500000);
    },
  );
}
