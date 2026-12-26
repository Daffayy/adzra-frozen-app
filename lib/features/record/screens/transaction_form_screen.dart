import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_strings.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/confirm_delete_dialog.dart';
import '../../../core/widgets/date_field.dart';
import '../../../core/widgets/product_picker_sheet.dart';
import '../../../data/database/app_database.dart';
import '../../../data/database/tables.dart';
import '../../../data/providers/data_providers.dart';
import '../../../data/repositories/stock_adjuster.dart';
import '../../cash_book/providers/refresh_money_data.dart';
import '../../product/providers/product_providers.dart';
import '../providers/record_providers.dart';
import '../widgets/stock_purchase_draft.dart';
import '../widgets/transaction_form_body.dart';

/// Form untuk mencatat atau mengubah satu transaksi nominal.
///
/// Dipakai untuk uang keluar (`TransactionType.expense`) dan tambah modal
/// (`TransactionType.capital`). Uang keluar punya bagian tambahan untuk
/// pembelian stok dari supplier. Kalau [existing] diisi, form berada dalam
/// mode ubah dan ada tombol Hapus.
class TransactionFormScreen extends ConsumerStatefulWidget {
  /// Jenis transaksi. Tidak boleh penjualan (penjualan punya layar sendiri).
  final TransactionType type;

  /// Transaksi yang diubah. `null` berarti mencatat transaksi baru.
  final CashTransaction? existing;

  const TransactionFormScreen({super.key, required this.type, this.existing})
    : assert(type != TransactionType.sale);

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  final StockPurchaseDraft _purchase = StockPurchaseDraft();
  late DateTime _date;

  // Pesan kesalahan. `null` berarti tidak ada.
  String? _amountError;
  String? _quantityError;

  bool get _isEditing => widget.existing != null;

  /// Pembelian stok hanya ada di uang keluar.
  bool get _canBuyStock => widget.type == TransactionType.expense;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _amountController = TextEditingController(
      text: existing == null ? '' : '${existing.amount}',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    final now = DateTime.now();
    _date = existing?.date ?? DateTime(now.year, now.month, now.day);
    if (existing != null && _canBuyStock) {
      _loadExistingPurchase(existing.id);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _purchase.dispose();
    super.dispose();
  }

  /// Memuat pembelian stok yang tersimpan (kalau ada) saat mengubah transaksi.
  Future<void> _loadExistingPurchase(int transactionId) async {
    final line = await ref
        .read(cashEntryRepositoryProvider)
        .getPurchaseLine(transactionId);
    if (line != null && mounted) {
      setState(
        () =>
            _purchase.choose(line.product, initialQuantity: line.item.quantity),
      );
    }
  }

  /// Judul layar sesuai jenis transaksi dan mode (baru atau ubah).
  String get _title {
    final isExpense = widget.type == TransactionType.expense;
    if (_isEditing) {
      return isExpense
          ? AppStrings.editExpenseTitle
          : AppStrings.editCapitalTitle;
    }
    return isExpense
        ? AppStrings.expenseFormTitle
        : AppStrings.capitalFormTitle;
  }

  /// Membuka pemilih tanggal.
  Future<void> _pickDate() async {
    final picked = await pickTransactionDate(context, _date);
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  /// Menampilkan daftar produk aktif, lalu memilih satu untuk pembelian stok.
  Future<void> _pickProduct() async {
    final products = await ref.read(productsProvider.future);
    final active = products.where((product) => product.isActive).toList();
    if (!mounted) {
      return;
    }
    if (active.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.noProductsToPick)),
      );
      return;
    }
    final picked = await showProductPicker(context, active);
    if (picked != null) {
      setState(() => _purchase.choose(picked));
    }
  }

  /// Memuat ulang layar lain yang menampilkan data transaksi dan stok.
  void _refreshOtherScreens() {
    refreshMoneyData(ref);
    ref.invalidate(noteSuggestionsProvider);
    ref.invalidate(productsProvider);
  }

  /// Pesan untuk owner kalau stok tidak cukup untuk membatalkan pembelian.
  SnackBar _stockErrorSnackBar(InsufficientStockException error) {
    return SnackBar(
      content: Text(
        AppStrings.cannotReverseStock(
          error.productName,
          error.availableStock,
          error.unit,
        ),
      ),
    );
  }

  /// Memeriksa isian, lalu menyimpan transaksi baru atau perubahan.
  Future<void> _save() async {
    final amount = parseAmount(_amountController.text);
    final quantityMissing = _purchase.isChosen && _purchase.quantity == null;
    setState(() {
      _amountError = amount == null ? AppStrings.amountInvalid : null;
      _quantityError = quantityMissing
          ? AppStrings.purchaseQuantityInvalid
          : null;
    });
    if (amount == null || quantityMissing) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = ref.read(cashEntryRepositoryProvider);
    final note = _noteController.text.trim();

    try {
      if (_isEditing) {
        await repository.updateEntry(
          id: widget.existing!.id,
          date: _date,
          amount: amount,
          note: note,
          purchase: _purchase.toPurchase(),
        );
      } else {
        await repository.addEntry(
          type: widget.type,
          date: _date,
          amount: amount,
          note: note,
          purchase: _purchase.toPurchase(),
        );
      }
      _refreshOtherScreens();
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text(AppStrings.saved)));
    } on InsufficientStockException catch (error) {
      messenger.showSnackBar(_stockErrorSnackBar(error));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.saveTransactionError)),
      );
    }
  }

  /// Meminta konfirmasi, lalu menghapus transaksi yang sedang diubah.
  Future<void> _delete() async {
    final confirmed = await confirmDelete(context);
    if (!confirmed || !mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref
          .read(cashEntryRepositoryProvider)
          .deleteEntry(widget.existing!.id);
      _refreshOtherScreens();
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text(AppStrings.deleted)));
    } on InsufficientStockException catch (error) {
      messenger.showSnackBar(_stockErrorSnackBar(error));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.deleteTransactionError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggestions =
        ref.watch(noteSuggestionsProvider(widget.type)).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: TransactionFormBody(
        date: _date,
        amountController: _amountController,
        noteController: _noteController,
        suggestions: suggestions,
        purchase: _canBuyStock ? _purchase : null,
        amountError: _amountError,
        quantityError: _quantityError,
        isEditing: _isEditing,
        onPickDate: _pickDate,
        onAmountChanged: () {
          if (_amountError != null) {
            setState(() => _amountError = null);
          }
        },
        onPickProduct: _pickProduct,
        onClearProduct: () => setState(_purchase.clear),
        onQuantityChanged: () => setState(() => _quantityError = null),
        onSave: _save,
        onDelete: _delete,
      ),
    );
  }
}
