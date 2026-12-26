import '../database/app_database.dart';

/// Satu baris rincian produk dalam sebuah transaksi, beserta data produknya.
///
/// Dipakai saat penjualan atau pembelian stok yang sudah tersimpan dibuka lagi untuk diubah.
class TransactionLine {
  /// Rincian yang tersimpan (jumlah dan harga satuan saat transaksi).
  final TransactionItem item;

  /// Produk yang terlibat (untuk menampilkan nama, satuan, dan stok).
  final Product product;

  const TransactionLine({required this.item, required this.product});
}
