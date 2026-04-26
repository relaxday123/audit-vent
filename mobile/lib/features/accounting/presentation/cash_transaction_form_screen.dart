import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/error/error_handler.dart';
import '../../../data/repository/auth_repository.dart';
import '../providers/accounting_providers.dart';

class CashTransactionFormScreen extends ConsumerStatefulWidget {
  const CashTransactionFormScreen({super.key});

  @override
  ConsumerState<CashTransactionFormScreen> createState() =>
      _CashTransactionFormScreenState();
}

class _CashTransactionFormScreenState
    extends ConsumerState<CashTransactionFormScreen> {
  String _type = 'RECEIPT';
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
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
      final data = {
        'amount': amount,
        if (_descCtrl.text.isNotEmpty) 'description': _descCtrl.text.trim(),
      };
      if (_type == 'RECEIPT') {
        await api.createReceipt(data);
      } else {
        await api.createPayment(data);
      }
      ref.invalidate(cashbookProvider);
      ref.invalidate(cashbookSummaryProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(_type == 'RECEIPT'
                  ? 'Phiếu thu đã tạo'
                  : 'Phiếu chi đã tạo')),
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
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo phiếu thu/chi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                  value: 'RECEIPT',
                  label: Text('Phiếu thu'),
                  icon: Icon(Icons.arrow_downward)),
              ButtonSegment(
                  value: 'PAYMENT',
                  label: Text('Phiếu chi'),
                  icon: Icon(Icons.arrow_upward)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _amountCtrl,
            decoration: const InputDecoration(
              labelText: 'Số tiền (đ) *',
              prefixIcon: Icon(Icons.attach_money),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descCtrl,
            decoration: const InputDecoration(
              labelText: 'Mô tả',
              prefixIcon: Icon(Icons.description),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(_type == 'RECEIPT' ? 'Tạo phiếu thu' : 'Tạo phiếu chi'),
          ),
        ],
      ),
    );
  }
}
