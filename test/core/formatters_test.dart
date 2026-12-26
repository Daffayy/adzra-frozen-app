import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/formatters.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('formatRupiah', () {
    test('menulis nol', () {
      expect(formatRupiah(0), 'Rp 0');
    });

    test('memakai titik sebagai pemisah ribuan', () {
      expect(formatRupiah(1234000), 'Rp 1.234.000');
      expect(formatRupiah(500), 'Rp 500');
    });

    test('menulis angka negatif dengan tanda minus di depan', () {
      expect(formatRupiah(-5000), '-Rp 5.000');
    });
  });

  group('formatMonthYear', () {
    test('menulis nama bulan lengkap dan tahun', () {
      expect(formatMonthYear(DateTime(2026, 10, 17)), 'Oktober 2026');
      expect(formatMonthYear(DateTime(2026, 12)), 'Desember 2026');
    });
  });

  group('formatDate', () {
    test('menulis tanggal dengan nama bulan singkat bahasa Indonesia', () {
      expect(formatDate(DateTime(2026, 12, 25)), '25 Des 2026');
      expect(formatDate(DateTime(2026, 10, 5)), '5 Okt 2026');
    });
  });
}
