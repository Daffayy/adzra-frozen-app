import '../data/database/app_database.dart';
import '../data/database/tables.dart';
import 'app_strings.dart';

/// Nama jenis pesanan untuk ditampilkan, contoh: "Diantar (delivery)".
String orderTypeName(OrderType orderType) {
  switch (orderType) {
    case OrderType.walkIn:
      return AppStrings.orderTypeWalkIn;
    case OrderType.delivery:
      return AppStrings.orderTypeDelivery;
  }
}

/// Teks keterangan sebuah transaksi untuk ditampilkan atau diekspor.
///
/// Kalau keterangan kosong, dipakai nama jenis transaksinya. Untuk penjualan
/// yang jenis pesanannya diketahui, jenis pesanan ditulis di dalam kurung,
/// contoh: "Penjualan (Diantar (delivery))".
/// Satu-satunya tempat aturan ini ditulis, dipakai Buku Kas dan ekspor.
String describeTransaction(CashTransaction transaction) {
  if (transaction.note.isNotEmpty) {
    return transaction.note;
  }
  switch (transaction.type) {
    case TransactionType.sale:
      final orderType = transaction.orderType;
      if (orderType == null) {
        return AppStrings.typeSale;
      }
      return '${AppStrings.typeSale} (${orderTypeName(orderType)})';
    case TransactionType.capital:
      return AppStrings.typeCapital;
    case TransactionType.expense:
      return AppStrings.typeExpense;
  }
}
