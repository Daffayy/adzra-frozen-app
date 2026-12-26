import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/data/calculators/report_calculator.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/models/report_models.dart';
import 'package:frozen_food_app/data/repositories/period_balance_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:frozen_food_app/data/services/cash_book_service.dart';
import 'package:frozen_food_app/data/services/report_service.dart';

/// Membuat transaksi contoh untuk test (tanpa database).
CashTransaction makeTransaction(
  DateTime date,
  TransactionType type,
  int amount,
) {
  return CashTransaction(
    id: 1,
    type: type,
    date: date,
    amount: amount,
    note: '',
  );
}

void main() {
  group('ReportPeriod', () {
    test('harian: satu hari', () {
      final period = ReportPeriod.forDate(
        ReportPeriodType.daily,
        DateTime(2026, 10, 17, 15, 30),
      );

      expect(period.start, DateTime(2026, 10, 17));
      expect(period.endExclusive, DateTime(2026, 10, 18));
      expect(period.lastDay, DateTime(2026, 10, 17));
    });

    test('mingguan: Senin sampai Minggu', () {
      // 17 Oktober 2026 jatuh pada hari Sabtu.
      final period = ReportPeriod.forDate(
        ReportPeriodType.weekly,
        DateTime(2026, 10, 17),
      );

      expect(period.start, DateTime(2026, 10, 12)); // Senin
      expect(period.lastDay, DateTime(2026, 10, 18)); // Minggu
    });

    test('mingguan: hari Senin dan Minggu masuk minggu yang sama', () {
      final monday = ReportPeriod.forDate(
        ReportPeriodType.weekly,
        DateTime(2026, 10, 12),
      );
      final sunday = ReportPeriod.forDate(
        ReportPeriodType.weekly,
        DateTime(2026, 10, 18),
      );

      expect(monday, sunday);
    });

    test('mingguan: melewati pergantian bulan dan tahun', () {
      // 1 Januari 2027 jatuh pada hari Jumat.
      final period = ReportPeriod.forDate(
        ReportPeriodType.weekly,
        DateTime(2027, 1, 1),
      );

      expect(period.start, DateTime(2026, 12, 28));
      expect(period.lastDay, DateTime(2027, 1, 3));
    });

    test('bulanan: tanggal 1 sampai akhir bulan', () {
      final period = ReportPeriod.forDate(
        ReportPeriodType.monthly,
        DateTime(2026, 12, 25),
      );

      expect(period.start, DateTime(2026, 12));
      expect(period.endExclusive, DateTime(2027, 1));
      expect(period.lastDay, DateTime(2026, 12, 31));
    });

    test('previous dan next saling berlawanan', () {
      for (final type in ReportPeriodType.values) {
        final period = ReportPeriod.forDate(type, DateTime(2026, 1, 15));

        expect(period.next().previous(), period);
        expect(period.previous().next(), period);
        expect(period.next().start, period.endExclusive);
      }
    });

    test('contains memeriksa batas periode', () {
      final period = ReportPeriod.forDate(
        ReportPeriodType.weekly,
        DateTime(2026, 10, 14),
      );

      expect(period.contains(DateTime(2026, 10, 12)), true);
      expect(period.contains(DateTime(2026, 10, 18, 23, 59)), true);
      expect(period.contains(DateTime(2026, 10, 19)), false);
      expect(period.contains(DateTime(2026, 10, 11)), false);
    });
  });

  group('ReportCalculator.buildBuckets', () {
    test('harian: satu kelompok berisi total masuk dan keluar', () {
      final period = ReportPeriod.forDate(
        ReportPeriodType.daily,
        DateTime(2026, 10, 17),
      );

      final buckets = ReportCalculator.buildBuckets(
        period: period,
        transactions: [
          makeTransaction(DateTime(2026, 10, 17), TransactionType.sale, 500000),
          makeTransaction(
            DateTime(2026, 10, 17),
            TransactionType.capital,
            100000,
          ),
          makeTransaction(
            DateTime(2026, 10, 17),
            TransactionType.expense,
            142000,
          ),
        ],
      );

      expect(buckets.length, 1);
      expect(buckets.single.moneyIn, 600000);
      expect(buckets.single.moneyOut, 142000);
    });

    test('mingguan: tujuh kelompok, satu per hari', () {
      final period = ReportPeriod.forDate(
        ReportPeriodType.weekly,
        DateTime(2026, 10, 12),
      );

      final buckets = ReportCalculator.buildBuckets(
        period: period,
        transactions: [
          makeTransaction(DateTime(2026, 10, 12), TransactionType.sale, 100),
          makeTransaction(DateTime(2026, 10, 14), TransactionType.expense, 40),
          makeTransaction(DateTime(2026, 10, 18), TransactionType.sale, 7),
        ],
      );

      expect(buckets.length, 7);
      expect(buckets[0].moneyIn, 100); // Senin
      expect(buckets[2].moneyOut, 40); // Rabu
      expect(buckets[6].moneyIn, 7); // Minggu
      expect(buckets[1].moneyIn + buckets[1].moneyOut, 0); // Selasa kosong
    });

    test('bulanan 31 hari: lima kelompok minggu', () {
      final period = ReportPeriod.forDate(
        ReportPeriodType.monthly,
        DateTime(2026, 10),
      );

      final buckets = ReportCalculator.buildBuckets(
        period: period,
        transactions: [
          makeTransaction(DateTime(2026, 10, 1), TransactionType.sale, 1),
          makeTransaction(DateTime(2026, 10, 7), TransactionType.sale, 2),
          makeTransaction(DateTime(2026, 10, 8), TransactionType.sale, 4),
          makeTransaction(DateTime(2026, 10, 31), TransactionType.expense, 8),
        ],
      );

      expect(buckets.length, 5);
      expect(buckets[0].start, DateTime(2026, 10, 1));
      expect(buckets[0].lastDay, DateTime(2026, 10, 7));
      expect(buckets[0].moneyIn, 3); // tanggal 1 dan 7
      expect(buckets[1].moneyIn, 4); // tanggal 8
      expect(buckets[4].start, DateTime(2026, 10, 29));
      expect(buckets[4].lastDay, DateTime(2026, 10, 31));
      expect(buckets[4].moneyOut, 8);
    });

    test('bulanan Februari 28 hari: empat kelompok', () {
      final period = ReportPeriod.forDate(
        ReportPeriodType.monthly,
        DateTime(2026, 2),
      );

      final buckets = ReportCalculator.buildBuckets(
        period: period,
        transactions: const [],
      );

      expect(buckets.length, 4);
      expect(buckets.last.lastDay, DateTime(2026, 2, 28));
    });

    test(
      'bulanan Februari 29 hari: lima kelompok, terakhir hanya tanggal 29',
      () {
        final period = ReportPeriod.forDate(
          ReportPeriodType.monthly,
          DateTime(2028, 2),
        );

        final buckets = ReportCalculator.buildBuckets(
          period: period,
          transactions: const [],
        );

        expect(buckets.length, 5);
        expect(buckets.last.start, DateTime(2028, 2, 29));
        expect(buckets.last.lastDay, DateTime(2028, 2, 29));
      },
    );

    test('transaksi di luar periode diabaikan', () {
      final period = ReportPeriod.forDate(
        ReportPeriodType.daily,
        DateTime(2026, 10, 17),
      );

      final buckets = ReportCalculator.buildBuckets(
        period: period,
        transactions: [
          makeTransaction(DateTime(2026, 10, 16), TransactionType.sale, 999),
          makeTransaction(DateTime(2026, 10, 18), TransactionType.sale, 999),
        ],
      );

      expect(buckets.single.moneyIn, 0);
    });
  });

  group('ReportService', () {
    late AppDatabase database;
    late TransactionRepository transactionRepository;
    late PeriodBalanceRepository periodBalanceRepository;
    late ReportService reportService;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      transactionRepository = TransactionRepository(database);
      periodBalanceRepository = PeriodBalanceRepository(database);
      reportService = ReportService(
        transactionRepository: transactionRepository,
        cashBookService: CashBookService(
          transactionRepository: transactionRepository,
          periodBalanceRepository: periodBalanceRepository,
        ),
      );
    });

    tearDown(() async {
      await database.close();
    });

    Future<void> add(DateTime date, TransactionType type, int amount) {
      return transactionRepository.addTransaction(
        type: type,
        date: date,
        amount: amount,
      );
    }

    test('periode tanpa transaksi: semua 0 dan saldo tetap', () async {
      await periodBalanceRepository.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 1000000,
      );

      final report = await reportService.getReport(
        ReportPeriod.forDate(ReportPeriodType.daily, DateTime(2026, 10, 17)),
      );

      expect(report.transactionCount, 0);
      expect(report.totalMoneyIn, 0);
      expect(report.totalMoneyOut, 0);
      expect(report.difference, 0);
      expect(report.closingBalance, 1000000);
    });

    test('harian: saldo akhir memuat transaksi hari-hari sebelumnya', () async {
      await periodBalanceRepository.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 1000000,
      );
      await add(DateTime(2026, 10, 5), TransactionType.sale, 500000);
      await add(DateTime(2026, 10, 17), TransactionType.expense, 142000);
      await add(DateTime(2026, 10, 20), TransactionType.sale, 999999);

      final report = await reportService.getReport(
        ReportPeriod.forDate(ReportPeriodType.daily, DateTime(2026, 10, 17)),
      );

      expect(report.totalMoneyIn, 0);
      expect(report.totalMoneyOut, 142000);
      expect(report.difference, -142000);
      // 1.000.000 + 500.000 - 142.000. Transaksi tanggal 20 belum ikut.
      expect(report.closingBalance, 1358000);
    });

    test('mingguan: total dan saldo akhir benar', () async {
      await periodBalanceRepository.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 0,
      );
      await add(DateTime(2026, 10, 12), TransactionType.sale, 300000);
      await add(DateTime(2026, 10, 14), TransactionType.capital, 200000);
      await add(DateTime(2026, 10, 16), TransactionType.expense, 100000);
      await add(DateTime(2026, 10, 19), TransactionType.sale, 50000);

      final report = await reportService.getReport(
        ReportPeriod.forDate(ReportPeriodType.weekly, DateTime(2026, 10, 14)),
      );

      expect(report.transactionCount, 3);
      expect(report.totalMoneyIn, 500000);
      expect(report.totalMoneyOut, 100000);
      expect(report.closingBalance, 400000);
      expect(report.buckets.length, 7);
    });

    test(
      'mingguan melewati pergantian bulan: saldo mengikuti bulan berikutnya',
      () async {
        await periodBalanceRepository.setOpeningBalance(
          year: 2026,
          month: 10,
          openingBalance: 1000000,
        );
        await add(DateTime(2026, 10, 30), TransactionType.sale, 200000);
        await add(DateTime(2026, 11, 2), TransactionType.expense, 50000);

        // Minggu 26 Okt - 1 Nov dan minggu 2 Nov - 8 Nov.
        final firstWeek = await reportService.getReport(
          ReportPeriod.forDate(ReportPeriodType.weekly, DateTime(2026, 10, 30)),
        );
        final secondWeek = await reportService.getReport(
          ReportPeriod.forDate(ReportPeriodType.weekly, DateTime(2026, 11, 2)),
        );

        expect(firstWeek.closingBalance, 1200000);
        expect(secondWeek.closingBalance, 1150000);
      },
    );

    test('bulanan: saldo akhir sama dengan saldo akhir Buku Kas', () async {
      await periodBalanceRepository.setOpeningBalance(
        year: 2026,
        month: 10,
        openingBalance: 1000000,
      );
      await add(DateTime(2026, 10, 5), TransactionType.sale, 500000);
      await add(DateTime(2026, 10, 31), TransactionType.expense, 200000);

      final report = await reportService.getReport(
        ReportPeriod.forDate(ReportPeriodType.monthly, DateTime(2026, 10, 1)),
      );

      expect(report.totalMoneyIn, 500000);
      expect(report.totalMoneyOut, 200000);
      expect(report.closingBalance, 1300000);
    });
  });
}
