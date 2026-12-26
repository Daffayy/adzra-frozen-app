import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/validators.dart';
import '../../../data/database/app_database.dart';
import '../../../data/providers/data_providers.dart';
import '../providers/product_providers.dart';
import '../../../core/widgets/form_text_field.dart';

/// Form untuk menambah atau mengubah satu produk.
///
/// Kalau [existing] diisi, form berada dalam mode ubah dan ada tombol
/// untuk menonaktifkan atau mengaktifkan kembali produk.
class ProductFormScreen extends ConsumerStatefulWidget {
  /// Produk yang diubah. `null` berarti menambah produk baru.
  final Product? existing;

  const ProductFormScreen({super.key, this.existing});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _unitController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;

  // Pesan kesalahan per kolom. `null` berarti kolom itu benar.
  String? _nameError;
  String? _unitError;
  String? _priceError;
  String? _stockError;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final product = widget.existing;
    _nameController = TextEditingController(text: product?.name ?? '');
    // Satuan "pcs" dipilih sebagai isian awal supaya owner tidak perlu mengetik.
    _unitController = TextEditingController(text: product?.unit ?? 'pcs');
    _priceController = TextEditingController(
      text: product == null ? '' : '${product.sellPrice}',
    );
    _stockController = TextEditingController(
      text: product == null ? '' : '${product.stock}',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  /// Menghapus semua pesan kesalahan saat owner mulai mengetik lagi.
  void _clearErrors() {
    setState(() {
      _nameError = null;
      _unitError = null;
      _priceError = null;
      _stockError = null;
    });
  }

  /// Memeriksa isian, lalu menyimpan produk baru atau perubahan.
  Future<void> _save() async {
    final name = _nameController.text.trim();
    final unit = _unitController.text.trim();
    final price = parseAmount(_priceController.text);
    final stock = parseStock(_stockController.text);

    setState(() {
      _nameError = name.isEmpty ? AppStrings.nameInvalid : null;
      _unitError = unit.isEmpty ? AppStrings.unitInvalid : null;
      _priceError = price == null ? AppStrings.priceInvalid : null;
      _stockError = stock == null ? AppStrings.stockInvalid : null;
    });
    if (name.isEmpty || unit.isEmpty || price == null || stock == null) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = ref.read(productRepositoryProvider);

    try {
      if (_isEditing) {
        await repository.updateProduct(
          id: widget.existing!.id,
          name: name,
          unit: unit,
          sellPrice: price,
          stock: stock,
        );
      } else {
        await repository.addProduct(
          name: name,
          unit: unit,
          sellPrice: price,
          stock: stock,
        );
      }
      ref.invalidate(productsProvider);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.productSaved)),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.productSaveError)),
      );
    }
  }

  /// Menonaktifkan produk yang sedang aktif, atau sebaliknya.
  Future<void> _toggleActive() async {
    final product = widget.existing!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await ref
          .read(productRepositoryProvider)
          .setProductActive(id: product.id, isActive: !product.isActive);
      ref.invalidate(productsProvider);
      navigator.pop();
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.productSaveError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? AppStrings.editProductTitle : AppStrings.addProductTitle,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.spacing),
        children: [
          FormTextField(
            controller: _nameController,
            label: AppStrings.productNameLabel,
            errorText: _nameError,
            maxLength: 100,
            onChanged: _clearErrors,
          ),
          FormTextField(
            controller: _unitController,
            label: AppStrings.productUnitLabel,
            errorText: _unitError,
            maxLength: 20,
            onChanged: _clearErrors,
          ),
          FormTextField(
            controller: _priceController,
            label: AppStrings.productPriceLabel,
            errorText: _priceError,
            maxLength: 12,
            isNumber: true,
            prefixText: 'Rp ',
            onChanged: _clearErrors,
          ),
          FormTextField(
            controller: _stockController,
            label: _isEditing
                ? AppStrings.currentStockLabel
                : AppStrings.initialStockLabel,
            errorText: _stockError,
            maxLength: 9,
            isNumber: true,
            onChanged: _clearErrors,
          ),
          ElevatedButton(onPressed: _save, child: const Text(AppStrings.save)),
          if (_isEditing) ...[
            const SizedBox(height: AppSizes.spacing),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
              ),
              onPressed: _toggleActive,
              child: Text(
                widget.existing!.isActive
                    ? AppStrings.deactivateProduct
                    : AppStrings.activateProduct,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
