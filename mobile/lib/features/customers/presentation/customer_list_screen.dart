import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/error/error_handler.dart';
import '../providers/customer_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');

class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  ConsumerState<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customerListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Khách hàng')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Tìm theo tên hoặc SĐT...',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(customerListProvider),
              child: customersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) =>
                    Center(child: Text(ErrorHandler.handle(err))),
                data: (customers) {
                  final query = _searchCtrl.text.toLowerCase();
                  final filtered = query.isEmpty
                      ? customers
                      : customers
                          .where((c) =>
                              c.name.toLowerCase().contains(query) ||
                              (c.phone?.contains(query) ?? false))
                          .toList();
                  if (filtered.isEmpty) {
                    return const Center(
                        child: Text('Không tìm thấy khách hàng'));
                  }
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final c = filtered[i];
                      final debtPct =
                          c.debtLimit > 0 ? c.totalDebt / c.debtLimit : 0.0;
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(c.name.isNotEmpty
                                ? c.name[0].toUpperCase()
                                : '?'),
                          ),
                          title: Text(c.name),
                          subtitle: Text(c.phone ?? ''),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${_currencyFmt.format(c.totalDebt)}đ',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: debtPct > 0.8 ? Colors.red : null,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (c.debtLimit > 0)
                                SizedBox(
                                  width: 60,
                                  child: LinearProgressIndicator(
                                    value: debtPct.clamp(0, 1).toDouble(),
                                    backgroundColor: Colors.grey.shade200,
                                    valueColor: AlwaysStoppedAnimation(
                                      debtPct > 0.8 ? Colors.red : Colors.green,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          onTap: () {
                            if (c.id != null) context.go('/customers/${c.id}');
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/customers/new'),
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
