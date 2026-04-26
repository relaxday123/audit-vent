import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/error/error_handler.dart';
import '../providers/audit_providers.dart';
import '../../../shared/widgets/menu_button.dart';

class AuditListScreen extends ConsumerWidget {
  const AuditListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(auditSessionListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kiểm kê kho'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(auditSessionListProvider),
          ),
          const MenuButton(),
        ],
      ),
      body: sessionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ErrorHandler.handle(err)),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => ref.invalidate(auditSessionListProvider),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
        data: (sessions) => sessions.isEmpty
            ? const Center(
                child: Text('Chưa có phiên kiểm kê.\nNhấn + để tạo mới.',
                    textAlign: TextAlign.center))
            : ListView.builder(
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            _statusColor(session.status).withValues(alpha: 0.2),
                        child: Icon(
                          _statusIcon(session.status),
                          color: _statusColor(session.status),
                        ),
                      ),
                      title: Text(session.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(session.warehouseName),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _StatusChip(status: session.status),
                              const SizedBox(width: 8),
                              Text(
                                '${session.countedLines}/${session.totalLines} đã đếm',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          if (session.totalLines > 0) ...[
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: session.progress,
                              backgroundColor: Colors.grey.shade200,
                            ),
                          ],
                        ],
                      ),
                      isThreeLine: true,
                      trailing: Text(session.startDate,
                          style: Theme.of(context).textTheme.bodySmall),
                      onTap: () => context.push('/audit/${session.id}'),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/audit/new'),
        icon: const Icon(Icons.add),
        label: const Text('Kiểm kê mới'),
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'OPEN' => Colors.blue,
      'IN_REVIEW' => Colors.orange,
      'APPROVED' => Colors.green,
      'CLOSED' => Colors.grey,
      _ => Colors.grey,
    };
  }

  IconData _statusIcon(String status) {
    return switch (status) {
      'OPEN' => Icons.play_circle_outline,
      'IN_REVIEW' => Icons.rate_review_outlined,
      'APPROVED' => Icons.check_circle_outline,
      'CLOSED' => Icons.lock_outline,
      _ => Icons.help_outline,
    };
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'OPEN' => Colors.blue,
      'IN_REVIEW' => Colors.orange,
      'APPROVED' => Colors.green,
      'CLOSED' => Colors.grey,
      _ => Colors.grey,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        _translateStatus(status),
        style:
            TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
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
}
