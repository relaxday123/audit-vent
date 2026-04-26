import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/error/error_handler.dart';
import '../../../data/repository/audit_repository.dart';
import '../providers/audit_providers.dart';

class AuditDetailScreen extends ConsumerStatefulWidget {
  final String sessionId;
  const AuditDetailScreen({super.key, required this.sessionId});

  @override
  ConsumerState<AuditDetailScreen> createState() => _AuditDetailScreenState();
}

class _AuditDetailScreenState extends ConsumerState<AuditDetailScreen> {
  bool _isLoading = false;

  Future<void> _submitForReview() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(auditRepositoryProvider);
      await repo.submitForReview(widget.sessionId);
      ref.invalidate(auditSessionDetailProvider(widget.sessionId));
      ref.invalidate(auditSessionListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã gửi để xét duyệt')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _approve() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Duyệt kiểm kê'),
        content: const Text(
          'Thao tác này sẽ điều chỉnh số lượng tồn kho theo số liệu thực tế. '
          'Không thể hoàn tác. Tiếp tục?',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Duyệt')),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(auditRepositoryProvider);
      await repo.approveSession(widget.sessionId);
      ref.invalidate(auditSessionDetailProvider(widget.sessionId));
      ref.invalidate(auditSessionListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Kiểm kê đã duyệt — tồn kho đã được điều chỉnh')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showCountDialog(dynamic line) {
    final qtyController = TextEditingController(
      text: line.actualQty?.toString() ?? '',
    );
    final noteController = TextEditingController(text: line.note ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(line.productName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SL hệ thống: ${line.systemQty}',
                style: const TextStyle(fontWeight: FontWeight.w500)),
            if (line.productBarcode != null)
              Text('Mã vạch: ${line.productBarcode}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: qtyController,
              decoration: const InputDecoration(
                labelText: 'Số lượng thực tế',
                prefixIcon: Icon(Icons.production_quantity_limits),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Ghi chú (tùy chọn)',
                prefixIcon: Icon(Icons.note_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final qty = double.tryParse(qtyController.text);
              if (qty == null) return;

              try {
                final repo = ref.read(auditRepositoryProvider);
                await repo.recordCount(widget.sessionId, {
                  'productId': line.id,
                  'actualQty': qty,
                  if (noteController.text.isNotEmpty)
                    'note': noteController.text,
                });
                ref.invalidate(auditSessionDetailProvider(widget.sessionId));
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(ErrorHandler.handle(e))),
                  );
                }
              }
            },
            child: const Text('Lưu số đếm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync =
        ref.watch(auditSessionDetailProvider(widget.sessionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết kiểm kê'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.invalidate(auditSessionDetailProvider(widget.sessionId)),
          ),
        ],
      ),
      body: sessionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
        data: (session) => Column(
          children: [
            // Summary header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.name,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('${session.warehouseName} • ${session.startDate}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildStatusChip(session.status),
                      const SizedBox(width: 12),
                      Text(
                          '${session.countedLines}/${session.totalLines} đã đếm'),
                    ],
                  ),
                  if (session.totalLines > 0) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: session.progress),
                  ],
                  if (session.notes != null && session.notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(session.notes!,
                        style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ],
              ),
            ),

            // Action buttons
            if (session.status == 'OPEN' || session.status == 'IN_REVIEW')
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    if (session.status == 'OPEN') ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () => context.push('/scanner').then((result) {
                                    // After scan, could auto-open count dialog
                                  }),
                          icon: const Icon(Icons.qr_code_scanner),
                          label: const Text('Quét & Đếm'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isLoading ? null : _submitForReview,
                          icon: const Icon(Icons.rate_review),
                          label: const Text('Gửi xét duyệt'),
                        ),
                      ),
                    ],
                    if (session.status == 'IN_REVIEW')
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isLoading ? null : _approve,
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Duyệt & Điều chỉnh'),
                        ),
                      ),
                  ],
                ),
              ),

            const Divider(),

            // Lines list
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Mặt hàng',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text('${session.lines?.length ?? 0} mặt hàng',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),

            Expanded(
              child: (session.lines == null || session.lines!.isEmpty)
                  ? const Center(
                      child: Text('Không có mặt hàng trong đợt kiểm kê này'))
                  : ListView.builder(
                      itemCount: session.lines!.length,
                      itemBuilder: (context, index) {
                        final line = session.lines![index];
                        final hasDiscrepancy = line.hasDiscrepancy;

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: line.isCounted
                                ? (hasDiscrepancy
                                    ? Colors.orange.shade100
                                    : Colors.green.shade100)
                                : Colors.grey.shade200,
                            child: Icon(
                              line.isCounted
                                  ? (hasDiscrepancy
                                      ? Icons.warning
                                      : Icons.check)
                                  : Icons.radio_button_unchecked,
                              color: line.isCounted
                                  ? (hasDiscrepancy
                                      ? Colors.orange
                                      : Colors.green)
                                  : Colors.grey,
                              size: 20,
                            ),
                          ),
                          title: Text(line.productName),
                          subtitle: Text(
                            line.isCounted
                                ? 'Hệ thống: ${line.systemQty} → Thực tế: ${line.actualQty}'
                                    '${hasDiscrepancy ? ' (${line.difference! > 0 ? '+' : ''}${line.difference})' : ''}'
                                : 'Hệ thống: ${line.systemQty} — Chưa đếm',
                          ),
                          trailing: session.status == 'OPEN'
                              ? IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _showCountDialog(line),
                                )
                              : null,
                          tileColor: hasDiscrepancy
                              ? Colors.orange.withValues(alpha: 0.05)
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _translateStatus(String status) {
    return switch (status) {
      'OPEN' => 'MỞ',
      'IN_REVIEW' => 'ĐANG XÉT DUYỆT',
      'APPROVED' => 'ĐÃ DUYỆT',
      'CLOSED' => 'ĐÃ ĐÓNG',
      _ => status.replaceAll('_', ' '),
    };
  }

  Widget _buildStatusChip(String status) {
    final color = switch (status) {
      'OPEN' => Colors.blue,
      'IN_REVIEW' => Colors.orange,
      'APPROVED' => Colors.green,
      'CLOSED' => Colors.grey,
      _ => Colors.grey,
    };
    return Chip(
      label: Text(_translateStatus(status),
          style: TextStyle(color: color, fontSize: 12)),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}
