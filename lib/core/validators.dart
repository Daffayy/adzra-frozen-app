/// Mengubah teks nominal uang menjadi angka rupiah.
///
/// Hasilnya `null` kalau teks kosong, bukan angka, atau tidak lebih dari 0.
/// Nominal transaksi harus selalu lebih dari 0.
int? parseAmount(String text) {
  final value = int.tryParse(text.trim());
  if (value == null || value <= 0) {
    return null;
  }
  return value;
}

/// Mengubah teks jumlah stok menjadi angka.
///
/// Teks kosong dianggap 0. Hasilnya `null` kalau teks bukan angka bulat
/// atau bernilai negatif. Stok boleh 0 tetapi tidak boleh minus.
int? parseStock(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) {
    return 0;
  }
  final value = int.tryParse(trimmed);
  if (value == null || value < 0) {
    return null;
  }
  return value;
}
