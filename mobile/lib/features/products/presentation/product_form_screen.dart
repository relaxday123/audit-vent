import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/repository/product_repository.dart';
import '../../../core/error/error_handler.dart';
import '../providers/product_providers.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final String? productId;
  const ProductFormScreen({super.key, this.productId});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _skuController = TextEditingController();
  final _baseUnitController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _salePriceController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;
  bool _didInitForm = false;

  bool get isEditing => widget.productId != null;

  Future<void> _scanBarcode() async {
    final result = await context.push(
      '/scanner',
      extra: const {'mode': 'barcode_only'},
    );

    if (!mounted || result == null) return;

    final scannedBarcode = switch (result) {
      String value => value,
      Map<String, dynamic> value => (value['barcode'] as String?) ?? '',
      _ => '',
    };

    if (scannedBarcode.trim().isEmpty) return;

    setState(() {
      _barcodeController.text = scannedBarcode.trim();
    });
  }

  Future<void> _loadProductForEdit() async {
    if (!isEditing) return;
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(productRepositoryProvider);
      final product = await repo.getProductById(widget.productId!);
      if (product == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Không tìm thấy sản phẩm')),
          );
        }
        return;
      }
      if (!mounted) return;
      _nameController.text = product.name;
      _barcodeController.text = product.barcode ?? '';
      _skuController.text = product.sku ?? '';
      _baseUnitController.text = product.baseUnit;
      _costPriceController.text = product.costPrice?.toString() ?? '';
      _salePriceController.text = product.salePrice?.toString() ?? '';
      _descriptionController.text = product.description ?? '';
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải sản phẩm: ${ErrorHandler.handle(e)}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitForm) return;
    _didInitForm = true;

    final extra = GoRouterState.of(context).extra;
    if (extra is Map<String, dynamic>) {
      _barcodeController.text = (extra['barcode'] as String?) ?? '';
      _nameController.text = (extra['name'] as String?) ?? '';
      _skuController.text = (extra['sku'] as String?) ?? '';
      _baseUnitController.text = (extra['baseUnit'] as String?) ?? 'pcs';
      final cost = extra['costPrice'];
      if (cost != null) _costPriceController.text = cost.toString();
      final sale = extra['salePrice'];
      if (sale != null) _salePriceController.text = sale.toString();
      _descriptionController.text = (extra['description'] as String?) ?? '';
    } else {
      _baseUnitController.text = 'pcs';
      _loadProductForEdit();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _skuController.dispose();
    _baseUnitController.dispose();
    _costPriceController.dispose();
    _salePriceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final data = {
        'name': _nameController.text.trim(),
        'barcode': _barcodeController.text.trim().isEmpty
            ? null
            : _barcodeController.text.trim(),
        'sku': _skuController.text.trim().isEmpty
            ? null
            : _skuController.text.trim(),
        'baseUnit': _baseUnitController.text.trim(),
        'costPrice': _costPriceController.text.isEmpty
            ? null
            : double.tryParse(_costPriceController.text),
        'salePrice': _salePriceController.text.isEmpty
            ? null
            : double.tryParse(_salePriceController.text),
        'description': _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      };

      final repo = ref.read(productRepositoryProvider);
      if (isEditing) {
        await repo.updateProduct(widget.productId!, data);
      } else {
        await repo.createProduct(data);
      }
      ref.invalidate(productListProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(isEditing ? 'Đã cập nhật sản phẩm' : 'Đã lưu sản phẩm')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        final userMessage = ErrorHandler.handle(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userMessage),
            backgroundColor: Colors.red.shade600,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Chỉnh sửa sản phẩm' : 'Sản phẩm mới'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên sản phẩm *'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Tên là bắt buộc' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _barcodeController,
                decoration: InputDecoration(
                  labelText: 'Mã vạch',
                  suffixIcon: IconButton(
                    tooltip: 'Quét mã vạch',
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: _scanBarcode,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _skuController,
                decoration: const InputDecoration(labelText: 'SKU'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _baseUnitController,
                decoration: const InputDecoration(
                    labelText: 'Đơn vị cơ bản (VD: cái, kg) *'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Đơn vị là bắt buộc' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _costPriceController,
                      decoration: const InputDecoration(labelText: 'Giá vốn'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _salePriceController,
                      decoration: const InputDecoration(labelText: 'Giá bán'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Lưu sản phẩm'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
