import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/error/error_handler.dart';
import '../../../data/repository/auth_repository.dart';
import '../providers/debt_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _dateFmt = DateFormat('dd/MM/yyyy HH:mm');

class DebtPaymentScreen extends ConsumerStatefulWidget {
  final String customerId;
  const DebtPaymentScreen({super.key, required this.customerId});

  @override
  ConsumerState<DebtPaymentScreen> createState() => _DebtPaymentScreenState();
}

class _DebtPaymentScreenState extends ConsumerState<DebtPaymentScreen> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final api = ref.read(apiServiceProvider);
      await api.recordDebtPayment(widget.customerId, {
        'amount': amount,
        if (_noteCtrl.text.isNotEmpty) 'note': _noteCtrl.text.trim(),
      });
      ref.invalidate(debtListProvider);
      ref.invalidate(debtPaymentHistoryProvider(widget.customerId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thanh toán thành công')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync =
        ref.watch(debtPaymentHistoryProvider(widget.customerId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán công nợ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Số tiền thanh toán',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _amountCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Số tiền (đ) *',
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Ghi chú',
                      prefixIcon: Icon(Icons.note),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Xác nhận thanh toán'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Lịch sử thanh toán', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          historyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Text(ErrorHandler.handle(err)),
            data: (payments) {
              if (payments.isEmpty) return const Text('Chưa có lịch sử');
              return Column(
                children: payments
                    .map((p) => Card(
                          child: ListTile(
                            leading:
                                const Icon(Icons.payment, color: Colors.green),
                            title: Text('${_currencyFmt.format(p.amount)}đ'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (p.paidAt != null)
                                  Text(_dateFmt.format(p.paidAt!)),
                                if (p.note != null && p.note!.isNotEmpty)
                                  Text(p.note!),
                              ],
                            ),
                            trailing: p.createdByName != null
                                ? Text(p.createdByName!)
                                : null,
                          ),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
