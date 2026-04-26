import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/error/error_handler.dart';
import '../../../core/security/permissions.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../data/models/auth_models.dart';
import '../../../core/providers/locale_provider.dart';

class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;

    if (auth.isLoading || user == null) {
      return Scaffold(body: child);
    }

    final destinations = _buildNavDestinations(user.roles);
    final currentIndex =
        _calculateIndex(GoRouterState.of(context).uri.toString(), user.roles);

    return Scaffold(
      drawer: _buildDrawer(context, ref, user),
      body: child,
      bottomNavigationBar: destinations.length < 2
          ? null
          : NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: (index) =>
                  _onTap(context, index, user.roles),
              destinations: destinations,
            ),
    );
  }

  List<NavigationDestination> _buildNavDestinations(Set<String> userRoles) {
    final destinations = <NavigationDestination>[];

    // 1. Dashboard - all users
    if (Permissions.canViewDashboard(userRoles)) {
      destinations.add(const NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: 'Tổng quan',
      ));
    }

    // 2. POS - Admin, Sales
    if (Permissions.canCreateSales(userRoles)) {
      destinations.add(const NavigationDestination(
        icon: Icon(Icons.point_of_sale_outlined),
        selectedIcon: Icon(Icons.point_of_sale),
        label: 'Bán hàng',
      ));
    }

    // 3. Products - all users
    if (Permissions.canViewProducts(userRoles)) {
      destinations.add(const NavigationDestination(
        icon: Icon(Icons.inventory_2_outlined),
        selectedIcon: Icon(Icons.inventory_2),
        label: 'Hàng hóa',
      ));
    }

    // 4. Customers - all users
    if (Permissions.canManageCustomers(userRoles)) {
      destinations.add(const NavigationDestination(
        icon: Icon(Icons.people_outline),
        selectedIcon: Icon(Icons.people),
        label: 'Khách hàng',
      ));
    }

    // 5. More - always
    destinations.add(const NavigationDestination(
      icon: Icon(Icons.menu),
      selectedIcon: Icon(Icons.menu_open),
      label: 'Thêm',
    ));

    return destinations;
  }

  int _calculateIndex(String location, Set<String> userRoles) {
    final destinations = _buildNavDestinations(userRoles);
    for (var i = 0; i < destinations.length; i++) {
      final label = destinations[i].label;
      if (label == 'Tổng quan' && location.startsWith('/dashboard')) return i;
      if (label == 'Bán hàng' &&
          (location.startsWith('/pos') || location.startsWith('/orders')))
        return i;
      if (label == 'Hàng hóa' && location.startsWith('/products')) return i;
      if (label == 'Khách hàng' && location.startsWith('/customers')) return i;
      if (label == 'Thêm' && _isMoreRoute(location)) return i;
    }
    return 0;
  }

  bool _isMoreRoute(String location) {
    return location.startsWith('/more') ||
        location.startsWith('/inventory') ||
        location.startsWith('/stock-in') ||
        location.startsWith('/stock-out') ||
        location.startsWith('/debt') ||
        location.startsWith('/accounting') ||
        location.startsWith('/payroll') ||
        location.startsWith('/audit') ||
        location.startsWith('/reports') ||
        location.startsWith('/scanner') ||
        location.startsWith('/account');
  }

  Widget _buildDrawer(BuildContext context, WidgetRef ref, UserModel? user) {
    final String fullName;
    if (user != null && user.fullName.isNotEmpty) {
      fullName = user.fullName;
    } else {
      fullName = user == null ? 'Người dùng' : (user.email.split('@').first);
    }
    final emailDisplay = user?.email ?? 'Chưa có email';

    String initials = 'U';
    final nameParts =
        fullName.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (nameParts.length >= 2) {
      initials = (nameParts.first[0] + nameParts.last[0]).toUpperCase();
    } else if (nameParts.isNotEmpty) {
      initials = nameParts.first[0].toUpperCase();
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Theme.of(context).primaryColor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 30,
                  child: Text(initials,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(color: Colors.white)),
                ),
                const SizedBox(height: 12),
                Text(fullName,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(emailDisplay,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.white70)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Cài đặt tài khoản'),
            onTap: () {
              Navigator.pop(context);
              context.go('/account');
            },
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Ngôn ngữ'),
            subtitle: Text(
                localeLabels[ref.read(localeProvider).languageCode] ??
                    'Tiếng Việt'),
            onTap: () {
              Navigator.pop(context);
              _showLanguagePicker(context, ref);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Trợ giúp & Hỗ trợ'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Trợ giúp & Hỗ trợ sắp ra mắt')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Giới thiệu'),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog(context);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _showLogoutConfirm(context, ref);
            },
          ),
        ],
      ),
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
                    color: isSelected ? Theme.of(context).primaryColor : null),
                const SizedBox(width: 12),
                Text(label,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Theme.of(context).primaryColor : null,
                    )),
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
        content: const Text('Bạn có chắc muốn đăng xuất?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hủy')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () {
              Navigator.of(ctx).pop();
              _performLogout(context, ref);
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  Future<void> _performLogout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authProvider).logout();
      if (!kIsWeb) {
        try {} catch (_) {}
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã đăng xuất thành công')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'InvenAudit',
      applicationVersion: '2.0.0',
      applicationLegalese: 'Copyright 2026 InvenAudit',
      children: [
        const Text(
            'Hệ thống kiểm kê kho và kế toán dành cho doanh nghiệp Việt Nam.')
      ],
    );
  }

  void _onTap(BuildContext context, int index, Set<String> userRoles) {
    final destinations = _buildNavDestinations(userRoles);
    if (index >= destinations.length) return;

    final label = destinations[index].label;
    switch (label) {
      case 'Tổng quan':
        context.go('/dashboard');
      case 'Bán hàng':
        context.go('/pos');
      case 'Hàng hóa':
        context.go('/products');
      case 'Khách hàng':
        context.go('/customers');
      case 'Thêm':
        context.go('/more');
    }
  }
}
