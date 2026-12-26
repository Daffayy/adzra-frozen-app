import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../report/providers/report_providers.dart';
import 'cash_book_providers.dart';

/// Memuat ulang semua layar yang menampilkan uang: Buku Kas, Beranda, dan Laporan.
///
/// Panggil setelah transaksi atau saldo awal berubah. Satu fungsi ini dipakai
/// di semua tempat supaya tidak ada layar yang lupa dimuat ulang.
void refreshMoneyData(WidgetRef ref) {
  ref.invalidate(cashBookMonthProvider);
  ref.invalidate(reportProvider);
}
