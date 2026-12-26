import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/validators.dart';

void main() {
  group('parseAmount', () {
    test('mengubah angka yang benar', () {
      expect(parseAmount('142000'), 142000);
      expect(parseAmount(' 500 '), 500);
    });

    test('menolak teks kosong', () {
      expect(parseAmount(''), isNull);
      expect(parseAmount('   '), isNull);
    });

    test('menolak nol dan angka negatif', () {
      expect(parseAmount('0'), isNull);
      expect(parseAmount('-5000'), isNull);
    });

    test('menolak teks yang bukan angka', () {
      expect(parseAmount('abc'), isNull);
      expect(parseAmount('1.5'), isNull);
    });
  });

  group('parseStock', () {
    test('mengubah angka yang benar, termasuk nol', () {
      expect(parseStock('20'), 20);
      expect(parseStock('0'), 0);
    });

    test('teks kosong dianggap 0', () {
      expect(parseStock(''), 0);
      expect(parseStock('  '), 0);
    });

    test('menolak angka negatif dan teks yang bukan angka', () {
      expect(parseStock('-1'), isNull);
      expect(parseStock('abc'), isNull);
      expect(parseStock('2.5'), isNull);
    });
  });
}
