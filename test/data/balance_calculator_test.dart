import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/data/calculators/balance_calculator.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';

/// Membuat transaksi contoh untuk test (tanpa database).
CashTransaction makeTransaction({
  required int id,
  required TransactionType type,
  required int amount,
  String note = '',
}) {
  return CashTransaction(
    id: id,
    type: type,
    date: DateTime(2026, 10, id),
    amount: amount,
    note: note,
  );
}

void main() {
  final sale = makeTransaction(
    id: 1,
    type: TransactionType.sale,
    amount: 500000,
  );
  final capital = makeTransaction(
    id: 2,
    type: TransactionType.capital,
    amount: 4000000,
  );
  final expense = makeTransaction(
    id: 3,
    type: TransactionType.expense,
    amount: 142000,
    note: 'Listrik',
  );

  group('isMoneyIn', () {
    test('penjualan dan tambah modal adalah uang masuk', () {
      expect(BalanceCalculator.isMoneyIn(TransactionType.sale), true);
      expect(BalanceCalculator.isMoneyIn(TransactionType.capital), true);
    });

    test('pengeluaran adalah uang keluar', () {
      expect(BalanceCalculator.isMoneyIn(TransactionType.expense), false);
    });
  });

  group('closingBalance', () {
    test('tanpa transaksi, saldo akhir sama dengan saldo awal', () {
      expect(
        BalanceCalculator.closingBalance(
          openingBalance: 1000000,
          transactions: [],
        ),
        1000000,
      );
    });

    test('saldo awal + uang masuk - uang keluar', () {
      expect(
        BalanceCalculator.closingBalance(
          openingBalance: 1000000,
          transactions: [sale, capital, expense],
        ),
        1000000 + 500000 + 4000000 - 142000,
      );
    });

    test('saldo awal berbeda menghasilkan saldo akhir berbeda', () {
      final transactions = [sale, expense];
      final first = BalanceCalculator.closingBalance(
        openingBalance: 0,
        transactions: transactions,
      );
      final second = BalanceCalculator.closingBalance(
        openingBalance: 2000000,
        transactions: transactions,
      );

      expect(second - first, 2000000);
    });
  });

  group('totalMoneyIn dan totalMoneyOut', () {
    test('menjumlahkan sesuai arah uang', () {
      final transactions = [sale, capital, expense];

      expect(BalanceCalculator.totalMoneyIn(transactions), 4500000);
      expect(BalanceCalculator.totalMoneyOut(transactions), 142000);
    });

    test('daftar kosong menghasilkan 0', () {
      expect(BalanceCalculator.totalMoneyIn([]), 0);
      expect(BalanceCalculator.totalMoneyOut([]), 0);
    });
  });

  group('buildLedgerRows', () {
    test('menghitung saldo berjalan di setiap baris', () {
      final rows = BalanceCalculator.buildLedgerRows(
        openingBalance: 1000000,
        transactions: [sale, expense, capital],
      );

      expect(rows.length, 3);
      expect(rows[0].moneyIn, 500000);
      expect(rows[0].moneyOut, 0);
      expect(rows[0].balance, 1500000);

      expect(rows[1].moneyIn, 0);
      expect(rows[1].moneyOut, 142000);
      expect(rows[1].balance, 1358000);

      expect(rows[2].moneyIn, 4000000);
      expect(rows[2].balance, 5358000);
    });

    test('saldo baris terakhir sama dengan saldo akhir', () {
      final transactions = [sale, expense, capital];

      final rows = BalanceCalculator.buildLedgerRows(
        openingBalance: 250000,
        transactions: transactions,
      );

      expect(
        rows.last.balance,
        BalanceCalculator.closingBalance(
          openingBalance: 250000,
          transactions: transactions,
        ),
      );
    });

    test('tanpa transaksi tidak ada baris', () {
      expect(
        BalanceCalculator.buildLedgerRows(
          openingBalance: 100,
          transactions: [],
        ),
        isEmpty,
      );
    });
  });
}
