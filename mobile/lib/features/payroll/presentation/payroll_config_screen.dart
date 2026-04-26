import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PayrollConfigScreen extends ConsumerWidget {
  const PayrollConfigScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cấu hình lương')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Cấu hình lương cơ bản và tỷ lệ hoa hồng cho từng nhân viên.\n\nTính năng đang phát triển.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
