import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/tables.dart';
import '../../../data/providers/data_providers.dart';

/// Daftar keterangan yang pernah dipakai untuk satu jenis transaksi.
/// Dipakai untuk saran otomatis di kolom keterangan.
///
/// Setelah catatan baru disimpan, panggil `ref.invalidate(noteSuggestionsProvider)`.
final noteSuggestionsProvider = FutureProvider.autoDispose
    .family<List<String>, TransactionType>((ref, type) {
      return ref.watch(transactionRepositoryProvider).getRecentNotes(type);
    });
