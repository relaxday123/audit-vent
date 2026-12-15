import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import '../../../core/error/error_handler.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/customer_model.dart';
import '../../../data/repository/auth_repository.dart';
import '../../inventory/providers/inventory_providers.dart';
import '../../products/providers/product_providers.dart';
import '../../customers/providers/customer_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _logger = Logger();

class POSScreen extends ConsumerStatefulWidget {
  const POSScreen({super.key});

  @override
  ConsumerState<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends ConsumerState<POSScreen> {
  final _searchCtrl = TextEditingController();
  CustomerModel? _selectedCustomer;
  String _priceTier = 'RETAIL';
  final List<_CartItem> _cart = [];
  double _discountAmount = 0;
  String _paymentStatus = 'PAID';
  bool _submitting = false;

  static const _tierLabels = {
    'RETAIL': 'Bán lẻ',
    'WHOLESALE': 'Bán buôn',
    'BULK': 'Số lượng lớn',
  };

  double get _subtotal => _cart.fold(0, (s, i) => s + i.total);
  double get _total => _subtotal - _discountAmount;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _addToCart(ProductModel product) {
    final existing = _cart.indexWhere((c) => c.product.id == product.id);
    setState(() {
      if (existing >= 0) {
        _cart[existing].quantity++;
      } else {
        _cart.add(
            _CartItem(product: product, quantity: 1, priceTier: _priceTier));
      }
    });
  }

  void _changeQty(int index, int delta) {
    setState(() {
      _cart[index].quantity += delta;
      if (_cart[index].quantity <= 0) _cart.removeAt(index);
    });
  }

  Future<void> _submitOrder() async {
    if (_cart.isEmpty) return;
    _logger.i('Submitting order with ${_cart.length} items, total: $_total');
    setState(() => _submitting = true);
    try {
      final api = ref.read(apiServiceProvider);
      await api.createOrder({
        if (_selectedCustomer?.id != null) 'customerId': _selectedCustomer!.id,
        'items': _cart
            .map((c) => {
                  'productId': c.product.id,
                  'priceTier': c.priceTier,
                  'unitPrice': c.unitPrice,
                  'quantity': c.quantity,
                })
            .toList(),
        if (_discountAmount > 0) 'discountAmount': _discountAmount,
        'paymentStatus': _paymentStatus,
        if (_paymentStatus == 'PAID') 'paidAmount': _total,
      });
      if (mounted) {
        ref.invalidate(customerListProvider);
        ref.invalidate(productListProvider);
        if (_selectedCustomer?.id != null) {
          ref.invalidate(customerByIdProvider(_selectedCustomer!.id!));
        }
        _logger.i('Order submitted successfully');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tạo đơn hàng thành công!')),
        );
        setState(() {
          _cart.clear();
          _discountAmount = 0;
          _selectedCustomer = null;
        });
      }
    } catch (e) {
      _logger.e('Order submission failed', error: e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showCustomerPicker(List<CustomerModel> customers) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final searchCtrl = TextEditingController();
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtered = searchCtrl.text.isEmpty
                ? customers
                : customers
                    .where((c) =>
                        c.name
                            .toLowerCase()
                            .contains(searchCtrl.text.toLowerCase()) ||
                        (c.phone?.contains(searchCtrl.text) ?? false))
                    .toList();
            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              maxChildSize: 0.95,
              minChildSize: 0.4,
              expand: false,
              builder: (ctx, scroll) => Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: searchCtrl,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Tìm khách hàng...',
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                      ),
                      onChanged: (_) => setSheetState(() {}),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      controller: scroll,
                      children: [
                        ListTile(
                          leading: const CircleAvatar(
                              child: Icon(Icons.person_outline)),
                          title: const Text('Khách lẻ'),
                          onTap: () {
                            setState(() => _selectedCustomer = null);
                            Navigator.pop(ctx);
                          },
                        ),
                        const Divider(height: 1),
                        ...filtered.map((c) => ListTile(
                              leading: CircleAvatar(
                                child:
                                    Text(c.name.isNotEmpty ? c.name[0] : '?'),
                              ),
                              title: Text(c.name),
                              subtitle: Text(c.phone ?? ''),
                              onTap: () {
                                setState(() => _selectedCustomer = c);
                                Navigator.pop(ctx);
                              },
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPriceTierPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text('Chọn bảng giá',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...['RETAIL', 'WHOLESALE', 'BULK'].map((tier) => ListTile(
                  title: Text(_tierLabels[tier]!),
                  trailing: _priceTier == tier
                      ? Icon(Icons.check,
                          color: Theme.of(context).colorScheme.primary)
                      : null,
                  onTap: () {
                    setState(() => _priceTier = tier);
                    Navigator.pop(ctx);
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _showOrderActions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('Xử lý đặt hàng'),
              onTap: () {
                Navigator.pop(ctx);
                _submitOrder();
              },
            ),
            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text('Lập phiếu thu'),
              onTap: () {
                Navigator.pop(ctx);
                context.go('/accounting/new');
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Thiết lập bán hàng'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productListProvider);
    final inventoryAsync = ref.watch(inventoryListProvider);
    final customersAsync = ref.watch(customerListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bán hàng'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.go('/orders'),
            tooltip: 'Lịch sử đơn hàng',
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => context.push('/scanner'),
            tooltip: 'Quét mã vạch',
          ),
        ],
      ),
      body: Column(
        children: [
          // Customer + price tier chips
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: customersAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (customers) => GestureDetector(
                      onTap: () => _showCustomerPicker(customers),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person_outline, size: 16),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                _selectedCustomer?.name ?? 'Khách lẻ',
                                style: theme.textTheme.bodySmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(Icons.chevron_right, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _showPriceTierPicker,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.price_change_outlined, size: 16),
                        const SizedBox(width: 4),
                        Text(_tierLabels[_priceTier]!,
                            style: theme.textTheme.bodySmall),
                        const Icon(Icons.chevron_right, size: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.tune),
                  onPressed: _showOrderActions,
                  tooltip: 'Tùy chọn',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),

          // Product search
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Tên, mã hàng, mã vạch, lô...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      onPressed: () => context.go('/products/new'),
                      tooltip: 'Thêm hàng hóa',
                    ),
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner, size: 20),
                      onPressed: () => context.push('/scanner'),
                      tooltip: 'Quét mã',
                    ),
                  ],
                ),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),

          // Product list
          Expanded(
            flex: 3,
            child: inventoryAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
              data: (inventory) {
                final availableProductKeys = inventory
                    .where((item) => item.quantity > 0)
                    .expand((item) => [
                          item.productSku?.toLowerCase(),
                          item.productBarcode?.toLowerCase(),
                        ])
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .toSet();

                return productsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) =>
                      Center(child: Text(ErrorHandler.handle(err))),
                  data: (products) {
                    final query = _searchCtrl.text.toLowerCase();
                    final inStockProducts = products.where((p) {
                      final sku = p.sku?.toLowerCase();
                      final barcode = p.barcode?.toLowerCase();
                      return (sku != null && availableProductKeys.contains(sku)) ||
                          (barcode != null &&
                              availableProductKeys.contains(barcode));
                    }).toList();
                    final filtered = query.isEmpty
                        ? inStockProducts
                        : inStockProducts
                            .where((p) =>
                                p.name.toLowerCase().contains(query) ||
                                (p.barcode?.toLowerCase().contains(query) ??
                                    false) ||
                                (p.sku?.toLowerCase().contains(query) ?? false))
                            .toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Text(
                            query.isEmpty
                                ? 'Không có sản phẩm còn tồn kho để bán'
                                : 'Không tìm thấy sản phẩm còn tồn kho',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: theme.colorScheme.outline)),
                      );
                    }

                    return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 72),
                  itemBuilder: (ctx, i) {
                    final p = filtered[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.inventory_2_outlined,
                          color: theme.colorScheme.onPrimaryContainer,
                          size: 22,
                        ),
                      ),
                      title: Text(
                        p.name,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        p.sku ?? p.barcode ?? '',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.outline),
                      ),
                      trailing: Text(
                        '${_currencyFmt.format(p.salePrice ?? 0)}đ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () => _addToCart(p),
                    );
                  },
                    );
                  },
                );
              },
            ),
          ),

          const Divider(height: 1),

          // Cart items
          if (_cart.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 160),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _cart.length,
                itemBuilder: (ctx, i) {
                  final item = _cart[i];
                  return ListTile(
                    dense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    title: Text(
                      item.product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      '${_currencyFmt.format(item.unitPrice)}đ × ${item.quantity}',
                      style: theme.textTheme.labelSmall,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_currencyFmt.format(item.total)}đ',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => _changeQty(i, -1),
                          child:
                              const Icon(Icons.remove_circle_outline, size: 20),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text('${item.quantity}',
                              style: theme.textTheme.bodySmall),
                        ),
                        GestureDetector(
                          onTap: () => _changeQty(i, 1),
                          child: const Icon(Icons.add_circle_outline, size: 20),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          // Checkout bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2))
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tổng: ${_currencyFmt.format(_total)}đ',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'PAID', label: Text('Tiền mặt')),
                        ButtonSegment(value: 'UNPAID', label: Text('Ghi nợ')),
                      ],
                      selected: {_paymentStatus},
                      onSelectionChanged: (s) =>
                          setState(() => _paymentStatus = s.first),
                      style: SegmentedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed:
                            _cart.isEmpty || _submitting ? null : _submitOrder,
                        child: _submitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Text(
                                _cart.isEmpty
                                    ? 'Chọn hàng hóa để bắt đầu'
                                    : 'Xác nhận đơn hàng (${_cart.length})',
                              ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      onPressed: _showOrderActions,
                      icon: const Icon(Icons.more_horiz),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItem {
  final ProductModel product;
  int quantity;
  String priceTier;

  _CartItem(
      {required this.product,
      required this.quantity,
      this.priceTier = 'RETAIL'});

  double get unitPrice => product.salePrice ?? 0;
  double get total => unitPrice * quantity;
}
