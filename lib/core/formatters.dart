import 'package:intl/intl.dart';

/// Locale Indonesia yang dipakai untuk format angka dan tanggal.
const String _indonesianLocale = 'id_ID';

/// Mengubah angka rupiah (int) menjadi teks, contoh: `1234000` -> `Rp 1.234.000`.
///
/// Angka negatif ditulis dengan tanda minus di depan, contoh: `-Rp 5.000`.
/// Ini satu-satunya tempat untuk memformat uang di seluruh aplikasi.
String formatRupiah(int amount) {
  final digits = NumberFormat('#,##0', _indonesianLocale).format(amount.abs());
  final sign = amount < 0 ? '-' : '';
  return '${sign}Rp $digits';
}

/// Mengubah tanggal menjadi nama bulan dan tahun, contoh: `Oktober 2026`.
String formatMonthYear(DateTime date) {
  return DateFormat('MMMM y', _indonesianLocale).format(date);
}

/// Mengubah tanggal menjadi teks, contoh: `25 Des 2026`.
///
/// Sebelum dipakai, `initializeDateFormatting('id_ID')` harus sudah dipanggil
/// (dilakukan di `main.dart`).
String formatDate(DateTime date) {
  return DateFormat('d MMM y', _indonesianLocale).format(date);
}

/// Mengubah tanggal menjadi nama hari singkat, contoh: `Sen`, `Sel`, `Rab`.
String formatWeekdayShort(DateTime date) {
  return DateFormat('E', _indonesianLocale).format(date);
}
