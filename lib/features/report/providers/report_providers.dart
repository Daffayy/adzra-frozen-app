import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/report_models.dart';
import '../../../data/providers/data_providers.dart';

/// Menyimpan periode laporan yang sedang dibuka (jenis dan tanggalnya).
class ReportPeriodNotifier extends Notifier<ReportPeriod> {
  @override
  ReportPeriod build() {
    return ReportPeriod.forDate(ReportPeriodType.daily, DateTime.now());
  }

  /// Mengganti jenis periode (harian, mingguan, atau bulanan).
  ///
  /// Kalau periode yang sedang dibuka memuat hari ini, periode baru juga
  /// memuat hari ini. Kalau tidak, periode baru memuat awal periode lama.
  void selectType(ReportPeriodType type) {
    final now = DateTime.now();
    final reference = state.contains(now) ? now : state.start;
    state = ReportPeriod.forDate(type, reference);
  }

  /// Pindah ke periode sebelumnya.
  void goToPrevious() {
    state = state.previous();
  }

  /// Pindah ke periode berikutnya.
  void goToNext() {
    state = state.next();
  }
}

/// Periode laporan yang sedang dibuka.
final reportPeriodProvider =
    NotifierProvider<ReportPeriodNotifier, ReportPeriod>(
      ReportPeriodNotifier.new,
    );

/// Isi laporan untuk satu periode.
///
/// Setelah data berubah, panggil `refreshMoneyData(ref)` supaya laporan
/// dimuat ulang.
final reportProvider = FutureProvider.autoDispose
    .family<ReportData, ReportPeriod>((ref, period) {
      return ref.watch(reportServiceProvider).getReport(period);
    });
