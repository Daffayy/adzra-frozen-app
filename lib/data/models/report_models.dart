/// Jenis periode laporan.
enum ReportPeriodType {
  /// Satu hari.
  daily,

  /// Satu minggu, dari Senin sampai Minggu.
  weekly,

  /// Satu bulan kalender.
  monthly,
}

/// Rentang waktu satu laporan. Dua periode yang jenis dan awalnya sama dianggap sama.
class ReportPeriod {
  final ReportPeriodType type;

  /// Hari pertama periode (jam 00:00).
  final DateTime start;

  const ReportPeriod._(this.type, this.start);

  /// Membuat periode yang memuat [date].
  ///
  /// Harian: hari itu. Mingguan: Senin sampai Minggu pada minggu itu.
  /// Bulanan: tanggal 1 sampai akhir bulan itu.
  factory ReportPeriod.forDate(ReportPeriodType type, DateTime date) {
    switch (type) {
      case ReportPeriodType.daily:
        return ReportPeriod._(type, DateTime(date.year, date.month, date.day));
      case ReportPeriodType.weekly:
        // `weekday` bernilai 1 untuk Senin sampai 7 untuk Minggu.
        return ReportPeriod._(
          type,
          DateTime(date.year, date.month, date.day - (date.weekday - 1)),
        );
      case ReportPeriodType.monthly:
        return ReportPeriod._(type, DateTime(date.year, date.month));
    }
  }

  /// Hari tepat setelah hari terakhir periode (jam 00:00). Batas ini TIDAK ikut periode.
  DateTime get endExclusive {
    switch (type) {
      case ReportPeriodType.daily:
        return DateTime(start.year, start.month, start.day + 1);
      case ReportPeriodType.weekly:
        return DateTime(start.year, start.month, start.day + 7);
      case ReportPeriodType.monthly:
        return DateTime(start.year, start.month + 1);
    }
  }

  /// Hari terakhir periode.
  DateTime get lastDay {
    final end = endExclusive;
    return DateTime(end.year, end.month, end.day - 1);
  }

  /// True kalau [date] berada di dalam periode ini.
  bool contains(DateTime date) {
    return !date.isBefore(start) && date.isBefore(endExclusive);
  }

  /// Periode tepat sebelumnya (dengan jenis yang sama).
  ReportPeriod previous() {
    switch (type) {
      case ReportPeriodType.daily:
        return ReportPeriod._(
          type,
          DateTime(start.year, start.month, start.day - 1),
        );
      case ReportPeriodType.weekly:
        return ReportPeriod._(
          type,
          DateTime(start.year, start.month, start.day - 7),
        );
      case ReportPeriodType.monthly:
        return ReportPeriod._(type, DateTime(start.year, start.month - 1));
    }
  }

  /// Periode tepat sesudahnya (dengan jenis yang sama).
  ReportPeriod next() => ReportPeriod._(type, endExclusive);

  @override
  bool operator ==(Object other) {
    return other is ReportPeriod && other.type == type && other.start == start;
  }

  @override
  int get hashCode => Object.hash(type, start);
}

/// Satu kelompok batang di grafik: uang masuk dan uang keluar pada satu rentang.
class ReportBucket {
  /// Hari pertama kelompok.
  final DateTime start;

  /// Hari terakhir kelompok.
  final DateTime lastDay;

  /// Total uang masuk di kelompok ini.
  final int moneyIn;

  /// Total uang keluar di kelompok ini.
  final int moneyOut;

  const ReportBucket({
    required this.start,
    required this.lastDay,
    required this.moneyIn,
    required this.moneyOut,
  });
}

/// Isi satu laporan.
class ReportData {
  final ReportPeriod period;

  /// Kelompok batang untuk grafik.
  final List<ReportBucket> buckets;

  /// Total uang masuk selama periode.
  final int totalMoneyIn;

  /// Total uang keluar selama periode.
  final int totalMoneyOut;

  /// Saldo pada akhir hari terakhir periode.
  final int closingBalance;

  /// Jumlah transaksi di periode ini (0 berarti laporan kosong).
  final int transactionCount;

  const ReportData({
    required this.period,
    required this.buckets,
    required this.totalMoneyIn,
    required this.totalMoneyOut,
    required this.closingBalance,
    required this.transactionCount,
  });

  /// Selisih = uang masuk - uang keluar. Bisa negatif.
  int get difference => totalMoneyIn - totalMoneyOut;
}
