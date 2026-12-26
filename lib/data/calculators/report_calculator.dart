import '../database/app_database.dart';
import '../models/report_models.dart';
import 'balance_calculator.dart';

/// Menghitung kelompok batang grafik laporan dari daftar transaksi.
///
/// Pembagian kelompok:
/// - Harian: satu kelompok (hari itu).
/// - Mingguan: tujuh kelompok, satu per hari.
/// - Bulanan: kelompok per minggu dalam bulan (tanggal 1-7, 8-14, 15-21,
///   22-28, dan 29 sampai akhir bulan).
class ReportCalculator {
  const ReportCalculator._();

  /// Membuat kelompok batang untuk [period].
  ///
  /// Transaksi di luar periode diabaikan.
  static List<ReportBucket> buildBuckets({
    required ReportPeriod period,
    required List<CashTransaction> transactions,
  }) {
    final ranges = _bucketRanges(period);

    return [
      for (final range in ranges)
        _buildBucket(range.start, range.endExclusive, transactions),
    ];
  }

  /// Menentukan rentang tiap kelompok untuk jenis periode.
  static List<({DateTime start, DateTime endExclusive})> _bucketRanges(
    ReportPeriod period,
  ) {
    switch (period.type) {
      case ReportPeriodType.daily:
        return [(start: period.start, endExclusive: period.endExclusive)];

      case ReportPeriodType.weekly:
        return [
          for (var dayIndex = 0; dayIndex < 7; dayIndex++)
            (
              start: DateTime(
                period.start.year,
                period.start.month,
                period.start.day + dayIndex,
              ),
              endExclusive: DateTime(
                period.start.year,
                period.start.month,
                period.start.day + dayIndex + 1,
              ),
            ),
        ];

      case ReportPeriodType.monthly:
        final ranges = <({DateTime start, DateTime endExclusive})>[];
        var bucketStart = period.start;
        while (bucketStart.isBefore(period.endExclusive)) {
          final nextStart = DateTime(
            bucketStart.year,
            bucketStart.month,
            bucketStart.day + 7,
          );
          // Kelompok terakhir tidak boleh melewati akhir bulan.
          final bucketEnd = nextStart.isAfter(period.endExclusive)
              ? period.endExclusive
              : nextStart;
          ranges.add((start: bucketStart, endExclusive: bucketEnd));
          bucketStart = bucketEnd;
        }
        return ranges;
    }
  }

  /// Menjumlahkan transaksi yang tanggalnya ada di [start] sampai sebelum [endExclusive].
  static ReportBucket _buildBucket(
    DateTime start,
    DateTime endExclusive,
    List<CashTransaction> transactions,
  ) {
    final inRange = transactions
        .where(
          (transaction) =>
              !transaction.date.isBefore(start) &&
              transaction.date.isBefore(endExclusive),
        )
        .toList();

    return ReportBucket(
      start: start,
      lastDay: DateTime(
        endExclusive.year,
        endExclusive.month,
        endExclusive.day - 1,
      ),
      moneyIn: BalanceCalculator.totalMoneyIn(inRange),
      moneyOut: BalanceCalculator.totalMoneyOut(inRange),
    );
  }
}
