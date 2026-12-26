import '../data/database/app_database.dart';
import '../data/database/tables.dart';
import 'app_strings.dart';

/// Teks keterangan sebuah transaksi untuk ditampilkan atau diekspor.
///
/// Kalau keterangan kosong, dipakai nama jenis transaksinya.
/// Satu-satunya tempat aturan ini ditulis, dipakai Buku Kas dan ekspor.
String describeTransaction(CashTransaction transaction) {
  if (transaction.note.isNotEmpty) {
    return transaction.note;
  }
  switch (transaction.type) {
    case TransactionType.sale:
      return AppStrings.typeSale;
    case TransactionType.capital:
      return AppStrings.typeCapital;
    case TransactionType.expense:
      return AppStrings.typeExpense;
  }
}
