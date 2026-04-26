import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/repository/transaction_repository.dart';
import '../../../core/error/error_handler.dart';

class StockOutFormScreen extends ConsumerStatefulWidget {
  const StockOutFormScreen({super.key});

  @override
  ConsumerState<StockOutFormScreen> createState() => _StockOutFormScreenState();
}

class _StockOutFormScreenState extends ConsumerState<StockOutFormScreen> {
  final _referenceController = TextEditingController();
  final _noteController = TextEditingController();
  final _receiverController = TextEditingController();
  final List<Map<String, dynamic>> _lines = [];
  bool _isSaving = false;

  @override
  void dispose() {
    _referenceController.dispose();
    _noteController.dispose();
    _receiverController.dispose();
    super.dispose();
  }

  void _addLineViaScan() {
    context.push('/scanner').then((result) {
      if (result != null && result is Map<String, dynamic>) {
        setState(() => _lines.add(result));
      }
    });
  }

  void _addLineManually() {
    showDialog(
      context: context,
      builder: (ctx) {
        final nameCtrl = TextEditingController();
        final qtyCtrl = TextEditingController(text: '1');
        final unitCtrl = TextEditingController(text: 'pcs');
        return AlertDialog(
          title: const Text('Thêm hàng hóa'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Tên sản phẩm')),
                const SizedBox(height: 8),
                TextField(
                    controller: qtyCtrl,
                    decoration: const InputDecoration(labelText: 'Số lượng'),
                    keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                TextField(
                    controller: unitCtrl,
                    decoration: const InputDecoration(labelText: 'Đơn vị')),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Hủy')),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                setState(() {
                  _lines.add({
                    'productName': nameCtrl.text,
                    'quantity': double.tryParse(qtyCtrl.text) ?? 1,
                    'unit': unitCtrl.text.isNotEmpty ? unitCtrl.text : 'pcs',
                  });
                });
              },
              child: const Text('Thêm'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _save() async {
    if (_lines.isEmpty) return;
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(transactionRepositoryProvider);
      await repo.createStockOut({
        'referenceNo': _referenceController.text.isNotEmpty
            ? _referenceController.text
            : null,
        'note': [
          if (_receiverController.text.isNotEmpty)
            'Người nhận: ${_receiverController.text}',
          if (_noteController.text.isNotEmpty) _noteController.text,
        ].join(' | ').isNotEmpty
            ? [
                if (_receiverController.text.isNotEmpty)
                  'Người nhận: ${_receiverController.text}',
                if (_noteController.text.isNotEmpty) _noteController.text,
              ].join(' | ')
            : null,
        'lines': _lines
            .map((l) => {
                  'productName': l['productName'],
                  'quantity': l['quantity'],
                  'unit': l['unit'],
                })
            .toList(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã tạo phiếu xuất kho')));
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
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xuất kho mới'),
        actions: [
          TextButton(
            onPressed: (_lines.isEmpty || _isSaving) ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Lưu'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _referenceController,
                  decoration: const InputDecoration(
                      labelText: 'Số phiếu',
                      prefixIcon: Icon(Icons.receipt_outlined)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _receiverController,
                  decoration: const InputDecoration(
                      labelText: 'Người nhận / Bộ phận',
                      prefixIcon: Icon(Icons.person_outlined)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                      labelText: 'Ghi chú',
                      prefixIcon: Icon(Icons.note_outlined)),
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Hàng hóa (${_lines.length})',
                    style: Theme.of(context).textTheme.titleMedium),
                Row(
                  children: [
                    IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: _addLineViaScan,
                        tooltip: 'Quét mã vạch'),
                    IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: _addLineManually,
                        tooltip: 'Thêm thủ công'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _lines.isEmpty
                ? const Center(
                    child: Text(
                        'Chưa có hàng hóa.\nQuét mã vạch hoặc thêm thủ công.',
                        textAlign: TextAlign.center))
                : ListView.builder(
                    itemCount: _lines.length,
                    itemBuilder: (context, index) {
                      final line = _lines[index];
                      return Dismissible(
                        key: ValueKey(line),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) =>
                            setState(() => _lines.removeAt(index)),
                        child: ListTile(
                          title: Text(line['productName'] ?? 'Không rõ'),
                          subtitle: Text('${line['quantity']} ${line['unit']}'),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
