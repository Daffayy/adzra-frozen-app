import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Pintu akses data saldo awal per bulan. Layar hanya boleh memakai kelas ini.
class PeriodBalanceRepository {
  final AppDatabase _database;

  PeriodBalanceRepository(this._database);

  /// Menyimpan saldo awal untuk satu bulan.
  /// Kalau bulan itu sudah punya saldo awal, nilainya diganti.
  Future<void> setOpeningBalance({
    required int year,
    required int month,
    required int openingBalance,
  }) {
    return _database
        .into(_database.periodBalances)
        .insertOnConflictUpdate(
          PeriodBalancesCompanion.insert(
            year: year,
            month: month,
            openingBalance: openingBalance,
          ),
        );
  }

  /// Mengambil saldo awal terbaru yang diisi SEBELUM bulan yang diminta.
  /// Hasilnya `null` kalau belum ada bulan sebelumnya yang punya saldo awal.
  Future<PeriodBalance?> getLatestBefore({
    required int year,
    required int month,
  }) {
    final query = _database.select(_database.periodBalances)
      ..where(
        (table) =>
            table.year.isSmallerThanValue(year) |
            (table.year.equals(year) & table.month.isSmallerThanValue(month)),
      )
      ..orderBy([
        (table) => OrderingTerm.desc(table.year),
        (table) => OrderingTerm.desc(table.month),
      ])
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// Mengambil saldo awal satu bulan. Hasilnya `null` kalau belum pernah diisi.
  Future<int?> getOpeningBalance({
    required int year,
    required int month,
  }) async {
    final query = _database.select(_database.periodBalances)
      ..where((table) => table.year.equals(year) & table.month.equals(month));
    final row = await query.getSingleOrNull();
    return row?.openingBalance;
  }
}
