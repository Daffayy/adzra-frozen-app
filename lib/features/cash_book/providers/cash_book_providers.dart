import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/ledger_models.dart';
import '../../../data/providers/data_providers.dart';

/// Menyimpan bulan yang sedang dibuka di layar Buku Kas.
///
/// Nilainya selalu tanggal 1 pada bulan itu, contoh: `DateTime(2026, 10)`.
class SelectedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  /// Pindah ke bulan sebelumnya.
  void goToPreviousMonth() {
    state = DateTime(state.year, state.month - 1);
  }

  /// Pindah ke bulan berikutnya.
  void goToNextMonth() {
    state = DateTime(state.year, state.month + 1);
  }
}

/// Bulan yang sedang dibuka di layar Buku Kas.
final selectedMonthProvider = NotifierProvider<SelectedMonthNotifier, DateTime>(
  SelectedMonthNotifier.new,
);

/// Isi Buku Kas untuk satu bulan. Kuncinya adalah tanggal 1 pada bulan itu.
///
/// Setelah data berubah, panggil `refreshMoneyData(ref)`
/// supaya layar memuat ulang.
final cashBookMonthProvider = FutureProvider.autoDispose
    .family<CashBookMonth, DateTime>((ref, month) {
      final service = ref.watch(cashBookServiceProvider);
      return service.getMonth(year: month.year, month: month.month);
    });
