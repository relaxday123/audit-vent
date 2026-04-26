import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/report_model.dart';
import '../../../data/repository/report_repository.dart';
import '../../../core/error/error_handler.dart';

class TransactionReportScreen extends ConsumerStatefulWidget {
  const TransactionReportScreen({super.key});

  @override
  ConsumerState<TransactionReportScreen> createState() =>
      _TransactionReportScreenState();
}

class _TransactionReportScreenState
    extends ConsumerState<TransactionReportScreen> {
  DateTimeRange? _dateRange;
  TransactionReportModel? _report;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Default to current month
    final now = DateTime.now();
    _dateRange = DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: now,
    );
    _loadReport();
  }

  Future<void> _loadReport() async {
    if (_dateRange == null) return;

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(reportRepositoryProvider);
      final report = await repo.getTransactionReport(
        _dateRange!.start.toIso8601String().substring(0, 10),
        _dateRange!.end.toIso8601String().substring(0, 10),
      );
      setState(() => _report = report);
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

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
      _loadReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo giao dịch'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _pickDateRange,
            tooltip: 'Chọn khoảng ngày',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _report == null
              ? const Center(child: Text('Chọn khoảng thời gian'))
              : Column(
                  children: [
                    // Date range & summary
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Column(
                        children: [
                          Text(
                            '${_report!.fromDate} → ${_report!.toDate}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _SummaryItem(
                                label: 'Nhập kho',
                                count: _report!.totalStockIn,
                                value: _report!.totalStockInValue,
                                color: Colors.green,
                              ),
                              _SummaryItem(
                                label: 'Xuất kho',
                                count: _report!.totalStockOut,
                                value: _report!.totalStockOutValue,
                                color: Colors.red,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Transaction items
                    Expanded(
                      child: _report!.items.isEmpty
                          ? const Center(
                              child: Text('Không có giao dịch trong kỳ này'))
                          : ListView.builder(
                              itemCount: _report!.items.length,
                              itemBuilder: (context, index) {
                                final item = _report!.items[index];
                                final isIn = item.transactionType == 'STOCK_IN';
                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: isIn
                                        ? Colors.green.shade100
                                        : Colors.red.shade100,
                                    child: Icon(
                                      isIn ? Icons.input : Icons.output,
                                      color: isIn ? Colors.green : Colors.red,
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    item.referenceNo ?? item.transactionType,
                                  ),
                                  subtitle: Text(
                                    '${item.warehouseName} • ${item.transactionDate}'
                                    '\n${item.lineCount} items • ₫${item.totalValue.toStringAsFixed(0)}'
                                    ' • ${item.status}',
                                  ),
                                  isThreeLine: true,
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final int count;
  final double value;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.count,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        Text('$count giao dịch', style: Theme.of(context).textTheme.bodySmall),
        Text('₫${value.toStringAsFixed(0)}',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
