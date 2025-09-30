import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthCubit>().state.user;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(
              user?.name ?? 'المشرف الرئيسي',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            accountEmail: Text(
              user?.email ?? 'admin@shoglana.com',
              style: const TextStyle(
                fontSize: 12,
              ),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: AppTheme.cardColor,
              child: Icon(
                Icons.admin_panel_settings,
                color: AppTheme.primaryColor,
                size: 36,
              ),
            ),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  context,
                  icon: Icons.dashboard,
                  title: 'لوحة التحكم',
                  route: '/admin/dashboard',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.people,
                  title: 'إدارة المستخدمين',
                  route: '/admin/users',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.engineering,
                  title: 'إدارة الحرفيين',
                  route: '/admin/workers',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.receipt_long,
                  title: 'إدارة الطلبات',
                  route: '/admin/orders',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.category,
                  title: 'إدارة الخدمات',
                  route: '/admin/services',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.payments,
                  title: 'إدارة المدفوعات',
                  route: '/admin/payments',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.notifications,
                  title: 'إدارة الإشعارات',
                  route: '/admin/notifications',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.bar_chart,
                  title: 'التقارير والإحصائيات',
                  route: '/admin/reports',
                ),
                const Divider(),
                _buildDrawerItem(
                  context,
                  icon: Icons.settings,
                  title: 'إعدادات النظام',
                  route: '/admin/settings',
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.errorColor),
            title: const Text(
              'تسجيل الخروج',
              style: TextStyle(
                color: AppTheme.errorColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              _confirmLogout(context);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
  }) {
    final isSelected = ModalRoute.of(context)?.settings.name == route;
    
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.primaryColor : AppTheme.textMedium,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppTheme.primaryColor : null,
        ),
      ),
      selected: isSelected,
      onTap: () {
        if (!isSelected) {
          Navigator.pop(context);
          Navigator.pushReplacementNamed(context, route);
        }
      },
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthCubit>().signOut();
              Navigator.pushReplacementNamed(context, '/admin/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
} 