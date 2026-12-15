import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/error/error_handler.dart';
import '../providers/product_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final _searchCtrl = TextEditingController();
  String _sortField =
      'newest'; // newest, oldest, price_asc, price_desc, name_az, name_za, stock_asc
  String _stockFilter = 'all'; // all, in_stock, out_of_stock

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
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
              Text('Sắp xếp hàng hóa',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _SortSection(
                  'THỜI GIAN',
                  [
                    _SortOption('Mới nhất', 'newest'),
                    _SortOption('Cũ nhất', 'oldest'),
                  ],
                  _sortField,
                  (v) => setSheetState(() => setState(() => _sortField = v))),
              _SortSection(
                  'GIÁ',
                  [
                    _SortOption('Tăng dần', 'price_asc'),
                    _SortOption('Giảm dần', 'price_desc'),
                  ],
                  _sortField,
                  (v) => setSheetState(() => setState(() => _sortField = v))),
              _SortSection(
                  'TÊN HÀNG',
                  [
                    _SortOption('A - Z', 'name_az'),
                    _SortOption('Z - A', 'name_za'),
                  ],
                  _sortField,
                  (v) => setSheetState(() => setState(() => _sortField = v))),
              _SortSection(
                  'TỒN KHO',
                  [
                    _SortOption('Tăng dần', 'stock_asc'),
                  ],
                  _sortField,
                  (v) => setSheetState(() => setState(() => _sortField = v))),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final productsAsync = ref.watch(productListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hàng hóa'),
        actions: [
          IconButton(
              icon: const Icon(Icons.search), onPressed: () => _toggleSearch()),
          IconButton(icon: const Icon(Icons.sort), onPressed: _showSortSheet),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Tên, mã hàng, mã vạch',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: () => context.push('/scanner'),
                      ),
                      TextButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _showSearch = false);
                        },
                        child: const Text('Hủy'),
                      ),
                    ],
                  ),
                  isDense: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),

          // Stock filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _FilterChip(
                    label: 'Tất cả loại hàng',
                    selected: _stockFilter == 'all',
                    onTap: () => setState(() => _stockFilter = 'all')),
                const SizedBox(width: 8),
                _FilterChip(
                    label: 'Còn hàng',
                    selected: _stockFilter == 'in_stock',
                    onTap: () => setState(() => _stockFilter = 'in_stock')),
                const SizedBox(width: 8),
                _FilterChip(
                    label: 'Hết hàng',
                    selected: _stockFilter == 'out_of_stock',
                    onTap: () => setState(() => _stockFilter = 'out_of_stock')),
              ],
            ),
          ),

          Expanded(
            child: productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(ErrorHandler.handle(err)),
                    const SizedBox(height: 8),
                    FilledButton.tonal(
                      onPressed: () => ref.invalidate(productListProvider),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
              data: (products) {
                // Apply filters
                var filtered = products.where((p) {
                  final q = _searchCtrl.text.toLowerCase();
                  final matchesSearch = q.isEmpty ||
                      p.name.toLowerCase().contains(q) ||
                      (p.barcode?.toLowerCase().contains(q) ?? false) ||
                      (p.sku?.toLowerCase().contains(q) ?? false);
                  if (!matchesSearch) return false;

                  final stockQuantity = p.stockQuantity ?? 0;
                  if (_stockFilter == 'out_of_stock') {
                    return stockQuantity <= 0;
                  }
                  if (_stockFilter == 'in_stock') {
                    return stockQuantity > 0;
                  }
                  return true;
                }).toList();

                // Apply sort
                switch (_sortField) {
                  case 'price_asc':
                    filtered.sort((a, b) =>
                        (a.salePrice ?? 0).compareTo(b.salePrice ?? 0));
                  case 'price_desc':
                    filtered.sort((a, b) =>
                        (b.salePrice ?? 0).compareTo(a.salePrice ?? 0));
                  case 'name_az':
                    filtered.sort((a, b) => a.name.compareTo(b.name));
                  case 'name_za':
                    filtered.sort((a, b) => b.name.compareTo(a.name));
                  case 'stock_asc':
                    filtered.sort((a, b) =>
                        (a.stockQuantity ?? 0).compareTo(b.stockQuantity ?? 0));
                }

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inventory_2_outlined,
                            size: 64, color: theme.colorScheme.outline),
                        const SizedBox(height: 16),
                        Text('Không tìm thấy sản phẩm',
                            style: theme.textTheme.titleMedium),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(productListProvider),
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          child: Text(
                            'Tổng tồn ${filtered.length} hàng hóa',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: theme.colorScheme.outline),
                          ),
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) {
                            final p = filtered[i];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              leading: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.inventory_2,
                                  color: theme.colorScheme.onPrimaryContainer,
                                  size: 24,
                                ),
                              ),
                              title: Text(
                                p.name,
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w500),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                p.sku ?? p.barcode ?? 'Chưa có mã',
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.outline),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${_currencyFmt.format(p.salePrice ?? 0)}đ',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Tồn: ${_quantityText(p.stockQuantity)}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () => context.go('/products/${p.id}'),
                            );
                          },
                          childCount: filtered.length,
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 80)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/products/new'),
        child: const Icon(Icons.add),
      ),
    );
  }

  String _quantityText(double? quantity) {
    if (quantity == null) return '-';
    if (quantity == quantity.truncateToDouble()) {
      return quantity.toInt().toString();
    }
    return NumberFormat('#,###.###', 'vi_VN').format(quantity);
  }

  bool _showSearch = false;

  void _toggleSearch() {
    setState(() {
      _showSearch = !_showSearch;
      if (!_showSearch) _searchCtrl.clear();
    });
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? primary : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selected ? Colors.white : Colors.grey.shade700,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _SortOption {
  final String label;
  final String value;
  const _SortOption(this.label, this.value);
}

class _SortSection extends StatelessWidget {
  final String title;
  final List<_SortOption> options;
  final String current;
  final ValueChanged<String> onChanged;
  const _SortSection(this.title, this.options, this.current, this.onChanged);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(title,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold,
                  )),
        ),
        ...options.map((o) => InkWell(
              onTap: () => onChanged(o.value),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(child: Text(o.label)),
                    if (current == o.value)
                      Icon(Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20),
                  ],
                ),
              ),
            )),
        const Divider(height: 1),
      ],
    );
  }
}
