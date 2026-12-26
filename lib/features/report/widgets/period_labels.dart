import '../../../core/formatters.dart';
import '../../../data/models/report_models.dart';

/// Tulisan di bawah satu kelompok batang grafik.
///
/// Harian: tanggalnya. Mingguan: nama hari singkat (`Sen`). Bulanan:
/// rentang tanggal (`1-7`).
String reportBucketLabel(ReportPeriodType type, ReportBucket bucket) {
  switch (type) {
    case ReportPeriodType.daily:
      return formatDate(bucket.start);
    case ReportPeriodType.weekly:
      return formatWeekdayShort(bucket.start);
    case ReportPeriodType.monthly:
      return '${bucket.start.day}-${bucket.lastDay.day}';
  }
}
