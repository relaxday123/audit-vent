import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/error/error_handler.dart';
import '../../../data/models/payroll_model.dart';
import '../../../data/repository/auth_repository.dart';
import '../providers/payroll_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _dateFmt = DateFormat('MM/yyyy');

const _bankApps = <String, String>{
  'vcb': 'Vietcombank',
  'bidv': 'BIDV',
  'acb': 'ACB',
  'icb': 'VietinBank',
  'ocb': 'OCB',
};

Future<void> showPayrollTransferSheet(
  BuildContext context,
  WidgetRef ref, {
  required int payrollId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => UncontrolledProviderScope(
      container: ProviderScope.containerOf(context),
      child: _PayrollTransferSheet(payrollId: payrollId, rootRef: ref),
    ),
  );
}

class _PayrollTransferSheet extends ConsumerStatefulWidget {
  final int payrollId;
  final WidgetRef rootRef;

  const _PayrollTransferSheet({
    required this.payrollId,
    required this.rootRef,
  });

  @override
  ConsumerState<_PayrollTransferSheet> createState() =>
      _PayrollTransferSheetState();
}

class _PayrollTransferSheetState extends ConsumerState<_PayrollTransferSheet> {
  PayrollTransferModel? _transfer;
  String _bankApp = 'vcb';
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      _bankApp = prefs.getString('payroll_paying_bank_app') ?? 'vcb';
      final api = ref.read(apiServiceProvider);
      final transfer = await api.getPayrollTransfer(widget.payrollId,
          payingBankApp: _bankApp);
      if (mounted) {
        setState(() {
          _transfer = transfer;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = ErrorHandler.handle(e);
          _loading = false;
        });
      }
    }
  }

  Future<void> _changeBankApp(String? value) async {
    if (value == null || value == _bankApp) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('payroll_paying_bank_app', value);
    setState(() => _bankApp = value);
    await _load();
  }

  Future<void> _copy(String label, String? value) async {
    if (value == null || value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã sao chép $label')),
    );
  }

  Future<void> _openBankApp() async {
    final url = _transfer?.vietQrDeeplinkUrl;
    if (url == null || url.isEmpty) return;
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Không mở được app ngân hàng. Vui lòng dùng QR hoặc sao chép thông tin.'),
        ),
      );
    }
  }

  Future<void> _markTransferred() async {
    final referenceCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đánh dấu đã chuyển?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: referenceCtrl,
              decoration:
                  const InputDecoration(labelText: 'Mã giao dịch (nếu có)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: 'Ghi chú'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Đã chuyển'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _saving = true);
    try {
      final api = ref.read(apiServiceProvider);
      final updated = await api.markPayrollTransferred(widget.payrollId, {
        'reference': referenceCtrl.text.trim(),
        'note': noteCtrl.text.trim(),
      });
      widget.rootRef.invalidate(payrollListProvider);
      widget.rootRef.invalidate(payrollDetailsProvider(widget.payrollId));
      if (mounted) {
        setState(() {
          _transfer = updated;
          _saving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã ghi nhận chuyển khoản')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    } finally {
      referenceCtrl.dispose();
      noteCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottom + 16),
        child: _loading
            ? const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              )
            : _error != null
                ? _TransferError(error: _error!, onRetry: _load)
                : _TransferContent(
                    transfer: _transfer!,
                    bankApp: _bankApp,
                    saving: _saving,
                    onBankAppChanged: _changeBankApp,
                    onCopy: _copy,
                    onOpenBankApp: _openBankApp,
                    onMarkTransferred:
                        _transfer!.isTransferred ? null : _markTransferred,
                  ),
      ),
    );
  }
}

class _TransferError extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _TransferError({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isMissingBank = error.contains('MISSING_BANK_ACCOUNT') ||
        error.contains('tài khoản ngân hàng');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.account_balance_outlined, size: 44),
        const SizedBox(height: 12),
        Text(error, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        if (isMissingBank)
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              context.go('/payroll/config');
            },
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Cấu hình tài khoản ngân hàng'),
          )
        else
          FilledButton(onPressed: onRetry, child: const Text('Thử lại')),
      ],
    );
  }
}

class _TransferContent extends StatelessWidget {
  final PayrollTransferModel transfer;
  final String bankApp;
  final bool saving;
  final ValueChanged<String?> onBankAppChanged;
  final Future<void> Function(String label, String? value) onCopy;
  final VoidCallback onOpenBankApp;
  final VoidCallback? onMarkTransferred;

  const _TransferContent({
    required this.transfer,
    required this.bankApp,
    required this.saving,
    required this.onBankAppChanged,
    required this.onCopy,
    required this.onOpenBankApp,
    required this.onMarkTransferred,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Chuyển lương',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (transfer.isTransferred)
                Chip(
                  label: const Text('Đã chuyển'),
                  backgroundColor: Colors.green.shade100,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${transfer.userName ?? 'NV #${transfer.userId}'} · ${_dateFmt.format(transfer.periodStart ?? DateTime.now())}',
          ),
          const SizedBox(height: 16),
          if (transfer.vietQrImageUrl != null)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  transfer.vietQrImageUrl!,
                  height: 260,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 120,
                    child: Center(child: Text('Không tải được mã VietQR')),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          _InfoRow('Số tiền', '${_currencyFmt.format(transfer.amount)}đ',
              onCopy: () =>
                  onCopy('số tiền', transfer.amount.toStringAsFixed(0))),
          _InfoRow('Ngân hàng', transfer.bankName ?? transfer.bankCode ?? ''),
          _InfoRow('Số tài khoản', transfer.accountNumber ?? '',
              onCopy: () => onCopy('số tài khoản', transfer.accountNumber)),
          _InfoRow('Tên tài khoản', transfer.accountName ?? '',
              onCopy: () => onCopy('tên tài khoản', transfer.accountName)),
          _InfoRow('Nội dung', transfer.transferContent ?? '',
              onCopy: () => onCopy('nội dung', transfer.transferContent)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: bankApp,
            decoration: const InputDecoration(
              labelText: 'App ngân hàng để mở',
              border: OutlineInputBorder(),
            ),
            items: _bankApps.entries
                .map((entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ))
                .toList(),
            onChanged: onBankAppChanged,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: transfer.isTransferred ? null : onOpenBankApp,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Mở app ngân hàng'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed:
                saving || transfer.isTransferred ? null : onMarkTransferred,
            icon: saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(saving ? 'Đang lưu...' : 'Đánh dấu đã chuyển'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onCopy;

  const _InfoRow(this.label, this.value, {this.onCopy});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(label, style: Theme.of(context).textTheme.labelMedium),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          if (onCopy != null)
            IconButton(
              icon: const Icon(Icons.copy, size: 18),
              onPressed: onCopy,
            ),
        ],
      ),
    );
  }
}
