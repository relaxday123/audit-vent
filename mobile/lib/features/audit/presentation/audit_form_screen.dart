import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/error/error_handler.dart';
import '../../../data/models/warehouse_model.dart';
import '../../../data/repository/audit_repository.dart';
import '../providers/audit_providers.dart';
import '../providers/warehouse_providers.dart';

class AuditFormScreen extends ConsumerStatefulWidget {
  const AuditFormScreen({super.key});

  @override
  ConsumerState<AuditFormScreen> createState() => _AuditFormScreenState();
}

class _AuditFormScreenState extends ConsumerState<AuditFormScreen> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  WarehouseModel? _selectedWarehouse;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_nameController.text.isEmpty || _selectedWarehouse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tên và Kho là bắt buộc')));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(auditRepositoryProvider);
      final session = await repo.createSession({
        'name': _nameController.text,
        'warehouseId': int.parse(_selectedWarehouse!.id),
        'notes':
            _notesController.text.isNotEmpty ? _notesController.text : null,
      });
      ref.invalidate(auditSessionListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'Đã tạo phiên kiểm kê với ${session.totalLines} mặt hàng')));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(ErrorHandler.handle(e))));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final warehousesAsync = ref.watch(warehouseListProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phiên kiểm kê mới'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _create,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Tạo'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Tên đợt kiểm kê *',
                hintText: 'VD: Kiểm kê tháng 4/2026',
                prefixIcon: Icon(Icons.assignment_outlined),
              ),
            ),
            const SizedBox(height: 16),
            // P0-MOB-05: warehouse dropdown instead of raw text field
            warehousesAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text(ErrorHandler.handle(e)),
              data: (warehouses) => DropdownButtonFormField<WarehouseModel>(
                // ignore: deprecated_member_use
                value: _selectedWarehouse,
                decoration: const InputDecoration(
                  labelText: 'Kho *',
                  prefixIcon: Icon(Icons.warehouse_outlined),
                ),
                items: warehouses
                    .map((w) => DropdownMenuItem(
                          value: w,
                          child: Text('${w.name} (${w.code})'),
                        ))
                    .toList(),
                onChanged: (w) => setState(() => _selectedWarehouse = w),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Ghi chú',
                hintText: 'Ghi chú tùy chọn cho đợt kiểm kê',
                prefixIcon: Icon(Icons.note_outlined),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                          'Tạo phiên kiểm kê sẽ tự động tải toàn bộ '
                          'mặt hàng tồn kho từ kho được chọn để kiểm đếm.',
                          style: TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
