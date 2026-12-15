import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_handler.dart';
import '../../../data/models/payroll_model.dart';
import '../../../data/repository/auth_repository.dart';
import '../providers/payroll_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _dateFmt = DateFormat('dd/MM/yyyy');

class PayrollConfigScreen extends ConsumerWidget {
  const PayrollConfigScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configsAsync = ref.watch(payrollSalaryConfigsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cấu hình lương')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(payrollSalaryConfigsProvider),
        child: configsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
          data: (configs) {
            if (configs.isEmpty) {
              return const Center(
                child: Text('Chưa có nhân viên Sales để cấu hình'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: configs.length,
              itemBuilder: (context, index) {
                final cfg = configs[index];
                final hasBank = (cfg.bankAccountNumber ?? '').isNotEmpty;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(_initials(cfg.fullName))),
                    title: Text(cfg.fullName ?? 'NV #${cfg.userId}'),
                    subtitle: Text(
                      'Lương: ${_currencyFmt.format(cfg.baseSalary)}đ · HH: ${(cfg.commissionRate * 100).toStringAsFixed(2)}%\n'
                      '${hasBank ? '${cfg.bankName ?? cfg.bankCode ?? 'Ngân hàng'} · ${cfg.bankAccountNumber}' : 'Chưa có tài khoản ngân hàng'}',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _showEditSheet(context, ref, cfg),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _initials(String? name) {
    final parts =
        (name ?? '').trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'NV';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  void _showEditSheet(
    BuildContext context,
    WidgetRef ref,
    SalaryConfigModel cfg,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SalaryConfigEditSheet(config: cfg, ref: ref),
    );
  }
}

class _SalaryConfigEditSheet extends StatefulWidget {
  final SalaryConfigModel config;
  final WidgetRef ref;

  const _SalaryConfigEditSheet({required this.config, required this.ref});

  @override
  State<_SalaryConfigEditSheet> createState() => _SalaryConfigEditSheetState();
}

class _SalaryConfigEditSheetState extends State<_SalaryConfigEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _baseSalaryCtrl;
  late final TextEditingController _commissionCtrl;
  late final TextEditingController _bankCodeCtrl;
  late final TextEditingController _bankBinCtrl;
  late final TextEditingController _bankNameCtrl;
  late final TextEditingController _accountNumberCtrl;
  late final TextEditingController _accountNameCtrl;
  late DateTime _effectiveDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _baseSalaryCtrl = TextEditingController(
      text: widget.config.baseSalary.toStringAsFixed(0),
    );
    _commissionCtrl = TextEditingController(
      text: (widget.config.commissionRate * 100).toStringAsFixed(2),
    );
    _bankCodeCtrl = TextEditingController(text: widget.config.bankCode ?? '');
    _bankBinCtrl = TextEditingController(text: widget.config.bankBin ?? '');
    _bankNameCtrl = TextEditingController(text: widget.config.bankName ?? '');
    _accountNumberCtrl =
        TextEditingController(text: widget.config.bankAccountNumber ?? '');
    _accountNameCtrl =
        TextEditingController(text: widget.config.bankAccountName ?? '');
    _effectiveDate = DateTime.now();
  }

  @override
  void dispose() {
    _baseSalaryCtrl.dispose();
    _commissionCtrl.dispose();
    _bankCodeCtrl.dispose();
    _bankBinCtrl.dispose();
    _bankNameCtrl.dispose();
    _accountNumberCtrl.dispose();
    _accountNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      initialDate: _effectiveDate,
    );
    if (picked != null) setState(() => _effectiveDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final baseSalary = double.parse(_baseSalaryCtrl.text.replaceAll(',', ''));
      final commissionPercent =
          double.parse(_commissionCtrl.text.replaceAll(',', '.'));
      final api = widget.ref.read(apiServiceProvider);
      await api.updateSalaryConfig(widget.config.userId, {
        'baseSalary': baseSalary,
        'commissionRate': commissionPercent / 100,
        'effectiveDate': _effectiveDate.toIso8601String().split('T')[0],
        'bankCode': _bankCodeCtrl.text.trim().toUpperCase(),
        'bankBin': _bankBinCtrl.text.trim(),
        'bankName': _bankNameCtrl.text.trim(),
        'bankAccountNumber': _accountNumberCtrl.text.trim(),
        'bankAccountName': _accountNameCtrl.text.trim().toUpperCase(),
      });
      widget.ref.invalidate(payrollSalaryConfigsProvider);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã lưu cấu hình lương')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottom + 16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cấu hình: ${widget.config.fullName ?? 'NV #${widget.config.userId}'}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _baseSalaryCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Lương cứng (VND)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final n = double.tryParse((value ?? '').replaceAll(',', ''));
                  if (n == null || n < 0) return 'Lương cứng không hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _commissionCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Tỷ lệ hoa hồng (%)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final n = double.tryParse((value ?? '').replaceAll(',', '.'));
                  if (n == null || n < 0 || n > 100) {
                    return 'Hoa hồng phải từ 0 đến 100%';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text('Ngày áp dụng: ${_dateFmt.format(_effectiveDate)}'),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: const Text('Chọn'),
                ),
              ),
              const Divider(height: 28),
              Text('Tài khoản nhận lương',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bankCodeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Mã ngân hàng (VD: VCB, BIDV)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bankBinCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'BIN ngân hàng (VD: 970436)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bankNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tên ngân hàng',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _accountNumberCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Số tài khoản',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return null;
                  if (v.length < 6 || v.length > 19) {
                    return 'Số tài khoản phải từ 6 đến 19 ký tự';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _accountNameCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Tên chủ tài khoản',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return null;
                  if (v.length < 5 || v.length > 50) {
                    return 'Tên chủ tài khoản phải từ 5 đến 50 ký tự';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Đang lưu...' : 'Lưu cấu hình'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
