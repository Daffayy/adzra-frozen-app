import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_strings.dart';
import '../../../core/widgets/confirm_delete_dialog.dart';
import '../../../core/widgets/date_field.dart';
import '../../../data/database/app_database.dart';
import '../../../data/database/tables.dart';
import '../../../data/providers/data_providers.dart';
import '../../../data/repositories/stock_adjuster.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../cash_book/providers/refresh_money_data.dart';
import '../../product/providers/product_providers.dart';
import '../../../core/widgets/product_picker_sheet.dart';
import '../widgets/sale_form_body.dart';
import '../widgets/sale_line_draft.dart';

/// Form untuk mencatat atau mengubah satu penjualan.
///
/// Owner memilih produk, mengisi jumlah (dan harga kalau perlu), lalu total
/// dihitung otomatis. Kalau [existing] diisi, form berada dalam mode ubah
/// dan ada tombol Hapus.
class SaleFormScreen extends ConsumerStatefulWidget {
  /// Penjualan yang diubah. `null` berarti mencatat penjualan baru.
  final CashTransaction? existing;

  const SaleFormScreen({super.key, this.existing});

  @override
  ConsumerState<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends ConsumerState<SaleFormScreen> {
  final List<SaleLineDraft> _lines = [];
  late DateTime _date;

  /// Jenis pesanan. Isian awalnya "datang ke toko" karena paling sering terjadi.
  OrderType _orderType = OrderType.walkIn;

  /// Pesan kesalahan di atas tombol Simpan. `null` berarti tidak ada.
  String? _errorMessage;

  /// True selama rincian penjualan lama sedang dimuat (mode ubah).
  bool _isLoading = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final now = DateTime.now();
    _date = existing?.date ?? DateTime(now.year, now.month, now.day);
    // Penjualan lama (sebelum ada pilihan ini) belum punya jenis pesanan.
    _orderType = existing?.orderType ?? OrderType.walkIn;
    if (existing != null) {
      _isLoading = true;
      _loadExistingLines(existing.id);
    }
  }

  @override
  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  /// Memuat rincian produk dari penjualan yang akan diubah.
  Future<void> _loadExistingLines(int transactionId) async {
    final saleLines = await ref
        .read(transactionRepositoryProvider)
        .getLinesOfTransaction(transactionId);
    if (!mounted) {
      return;
    }
    setState(() {
      for (final saleLine in saleLines) {
        _lines.add(
          SaleLineDraft(
            product: saleLine.product,
            quantity: saleLine.item.quantity,
            unitPrice: saleLine.item.unitPrice,
          ),
        );
      }
      _isLoading = false;
    });
  }

  /// Membuka pemilih tanggal.
  Future<void> _pickDate() async {
    final picked = await pickTransactionDate(context, _date);
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  /// Menampilkan daftar produk aktif yang belum dipilih, lalu menambahkan pilihannya.
  Future<void> _addProduct() async {
    final allProducts = await ref.read(productsProvider.future);
    final chosenIds = _lines.map((line) => line.product.id).toSet();
    final available = allProducts
        .where((product) => product.isActive && !chosenIds.contains(product.id))
        .toList();
    if (!mounted) {
      return;
    }

    if (available.isEmpty) {
      final message = allProducts.any((product) => product.isActive)
          ? AppStrings.allProductsAdded
          : AppStrings.noActiveProducts;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    final picked = await showProductPicker(context, available);
    if (picked != null) {
      setState(() {
        _errorMessage = null;
        _lines.add(SaleLineDraft(product: picked));
      });
    }
  }

  /// Mengeluarkan satu produk dari daftar.
  void _removeLine(SaleLineDraft line) {
    setState(() => _lines.remove(line));
    // Dibuang setelah frame selesai, karena kartunya masih memakai pengendali
    // teks ini sampai layar selesai digambar ulang.
    WidgetsBinding.instance.addPostFrameCallback((_) => line.dispose());
  }

  /// Memuat ulang layar lain yang menampilkan saldo dan stok.
  void _refreshOtherScreens() {
    refreshMoneyData(ref);
    ref.invalidate(productsProvider);
  }

  /// Memeriksa isian, lalu menyimpan penjualan baru atau perubahan.
  Future<void> _save() async {
    if (_lines.isEmpty) {
      setState(() => _errorMessage = AppStrings.noSaleItems);
      return;
    }
    if (_lines.any((line) => !line.isValid)) {
      setState(() => _errorMessage = AppStrings.saleLineInvalid);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = ref.read(saleRepositoryProvider);
    final items = [
      for (final line in _lines)
        NewTransactionItem(
          productId: line.product.id,
          quantity: line.quantity!,
          unitPrice: line.unitPrice!,
        ),
    ];

    try {
      if (_isEditing) {
        await repository.updateSale(
          id: widget.existing!.id,
          date: _date,
          orderType: _orderType,
          items: items,
        );
      } else {
        await repository.addSale(
          date: _date,
          orderType: _orderType,
          items: items,
        );
      }
      _refreshOtherScreens();
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text(AppStrings.saved)));
    } on InsufficientStockException catch (error) {
      setState(() {
        _errorMessage = AppStrings.insufficientStock(
          error.productName,
          error.availableStock,
          error.unit,
        );
      });
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.saveTransactionError)),
      );
    }
  }

  /// Meminta konfirmasi, lalu menghapus penjualan dan mengembalikan stoknya.
  Future<void> _delete() async {
    final confirmed = await confirmDelete(context);
    if (!confirmed || !mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(saleRepositoryProvider).deleteSale(widget.existing!.id);
      _refreshOtherScreens();
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text(AppStrings.deleted)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.deleteTransactionError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? AppStrings.editSaleTitle : AppStrings.saleFormTitle,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SaleFormBody(
              date: _date,
              orderType: _orderType,
              lines: _lines,
              errorMessage: _errorMessage,
              isEditing: _isEditing,
              onPickDate: _pickDate,
              onOrderTypeChanged: (orderType) =>
                  setState(() => _orderType = orderType),
              onLineChanged: () => setState(() => _errorMessage = null),
              onRemoveLine: _removeLine,
              onAddProduct: _addProduct,
              onSave: _save,
              onDelete: _delete,
            ),
    );
  }
}
