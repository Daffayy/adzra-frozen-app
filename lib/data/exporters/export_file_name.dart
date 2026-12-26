import 'package:intl/intl.dart';

import '../models/report_models.dart';

/// Nama file ekspor untuk satu periode, tanpa spasi supaya aman dibagikan.
///
/// Contoh: `buku_kas_harian_2026-10-17.pdf`,
/// `buku_kas_mingguan_2026-10-12_sd_2026-10-18.xlsx`,
/// `buku_kas_bulanan_2026-10.pdf`.
String exportFileName(ReportPeriod period, String extension) {
  final dayFormat = DateFormat('yyyy-MM-dd');

  switch (period.type) {
    case ReportPeriodType.daily:
      return 'buku_kas_harian_${dayFormat.format(period.start)}.$extension';
    case ReportPeriodType.weekly:
      final from = dayFormat.format(period.start);
      final until = dayFormat.format(period.lastDay);
      return 'buku_kas_mingguan_${from}_sd_$until.$extension';
    case ReportPeriodType.monthly:
      final month = DateFormat('yyyy-MM').format(period.start);
      return 'buku_kas_bulanan_$month.$extension';
  }
}
