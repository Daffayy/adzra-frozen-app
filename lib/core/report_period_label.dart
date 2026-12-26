import '../data/models/report_models.dart';
import 'formatters.dart';

/// Nama periode untuk ditampilkan di pemilih periode.
///
/// Harian: `17 Okt 2026`. Mingguan: `12 Okt 2026 - 18 Okt 2026`.
/// Bulanan: `Oktober 2026`.
String reportPeriodLabel(ReportPeriod period) {
  switch (period.type) {
    case ReportPeriodType.daily:
      return formatDate(period.start);
    case ReportPeriodType.weekly:
      return '${formatDate(period.start)} - ${formatDate(period.lastDay)}';
    case ReportPeriodType.monthly:
      return formatMonthYear(period.start);
  }
}
