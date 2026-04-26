import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/error/error_messages.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../core/providers/locale_provider.dart';

class MenuButton extends ConsumerWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;

    final fullName = (user != null && user.fullName.isNotEmpty)
        ? user.fullName
        : (user != null ? user.email.split('@').first : 'Người dùng');
    final email = user?.email ?? '';

    // Initials from full name words
    String initials = 'U';
    final parts =
        fullName.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      initials = (parts.first[0] + parts.last[0]).toUpperCase();
    } else if (parts.isNotEmpty) {
      initials = parts.first[0].toUpperCase();
    }

    return PopupMenuButton<String>(
      icon: const Icon(Icons.menu),
      offset: const Offset(0, 40),
      onSelected: (String value) {},
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                child: Text(initials, style: const TextStyle(fontSize: 10)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fullName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12)),
                  Text(email,
                      style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ],
          ),
          onTap: () {},
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'account',
          onTap: () => context.go('/account'),
          child: const Row(
            children: [
              Icon(Icons.person_outline, size: 20),
              SizedBox(width: 12),
              Text('Cài đặt tài khoản'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'language',
          child: Row(
            children: [
              const Icon(Icons.language, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ngôn ngữ'),
                    Text(
                      localeLabels[ref.read(localeProvider).languageCode] ??
                          'Tiếng Việt',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          onTap: () => _showLanguagePicker(context, ref),
        ),
        PopupMenuItem<String>(
          value: 'help',
          onTap: () {},
          child: const Row(
            children: [
              Icon(Icons.help_outline, size: 20),
              SizedBox(width: 12),
              Text('Trợ giúp & Hỗ trợ'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'about',
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'InvenAudit',
              applicationVersion: '2.0.0',
              applicationLegalese: 'Copyright 2026 InvenAudit',
              children: [
                const Text(
                  'Hệ thống kiểm kê kho và kế toán dành cho doanh nghiệp Việt Nam.',
                ),
              ],
            );
          },
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 20),
              SizedBox(width: 12),
              Text('Giới thiệu'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'logout',
          onTap: () {
            _showLogoutConfirm(context, ref);
          },
          child: const Row(
            children: [
              Icon(Icons.logout, size: 20, color: Colors.red),
              SizedBox(width: 12),
              Text('Đăng xuất', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref) {
    final current = ref.read(localeProvider);
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Chọn ngôn ngữ'),
        children: supportedLocales.map((locale) {
          final label =
              localeLabels[locale.languageCode] ?? locale.languageCode;
          final isSelected = locale.languageCode == current.languageCode;
          return SimpleDialogOption(
            onPressed: () {
              ref.read(localeProvider.notifier).setLocale(locale);
              Navigator.of(ctx).pop();
            },
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: isSelected ? Theme.of(context).primaryColor : null,
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Theme.of(context).primaryColor : null,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showLogoutConfirm(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(authProvider).logout();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(ErrorMessages.loggedOutSuccessfully),
                ),
              );
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}
