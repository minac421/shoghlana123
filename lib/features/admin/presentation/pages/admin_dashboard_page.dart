import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../widgets/admin_drawer.dart';
import '../widgets/admin_statistics_card.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({Key? key}) : super(key: key);

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم المشرف الرئيسي'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: const AdminDrawer(),
      body: BlocBuilder<AuthCubit, AuthState>(
        buildWhen: (previous, current) => 
            previous.status != current.status || 
            previous.user != current.user,
        builder: (context, state) {
          if (state.status != AuthStatus.authenticated || state.user?.isSuperAdmin != true) {
            // إعادة توجيه إلى صفحة تسجيل الدخول إذا لم يكن المستخدم مشرفًا
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushReplacementNamed('/admin/login');
            });
            return const Center(child: CircularProgressIndicator());
          }
          
          return _buildDashboardContent();
        },
      ),
    );
  }
  
  Widget _buildDashboardContent() {
    return RefreshIndicator(
      onRefresh: () async {
        // تحديث بيانات لوحة التحكم
        await Future.delayed(const Duration(seconds: 1));
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // شريط الترحيب
            _buildWelcomeCard(),
            const SizedBox(height: 24),
            
            // البطاقات الإحصائية
            _buildStatisticsSection(),
            const SizedBox(height: 24),
            
            // أحدث النشاطات
            _buildLatestActivities(),
            const SizedBox(height: 24),
            
            // قسم الإجراءات السريعة
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildWelcomeCard() {
    final user = context.read<AuthCubit>().state.user;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor.withOpacity(0.8), AppTheme.primaryColor.withOpacity(0.3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: AppTheme.cardColor.withOpacity(0.9),
            child: const Icon(
              Icons.admin_panel_settings,
              size: 32,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مرحباً، ${user?.name ?? "المشرف الرئيسي"}',
                  style: const TextStyle(
                    color: AppTheme.cardColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'آخر تسجيل دخول: ${DateTime.now().toString().substring(0, 16)}',
                  style: TextStyle(
                    color: AppTheme.cardColor.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatisticsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'الإحصائيات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                // الانتقال إلى صفحة الإحصائيات التفصيلية
              },
              icon: const Icon(Icons.insights, size: 16),
              label: const Text('عرض التفاصيل'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.5,
          children: const [
            AdminStatisticsCard(
              title: 'إجمالي المستخدمين',
              count: 1240,
              icon: Icons.people,
              color: AppTheme.primaryColor,
            ),
            AdminStatisticsCard(
              title: 'الحرفيين',
              count: 420,
              icon: Icons.engineering,
              color: AppTheme.successColor,
            ),
            AdminStatisticsCard(
              title: 'الطلبات النشطة',
              count: 87,
              icon: Icons.pending_actions,
              color: AppTheme.warningColor,
            ),
            AdminStatisticsCard(
              title: 'الإيرادات (ريال)',
              count: 45600,
              icon: Icons.attach_money,
              color: AppTheme.informationColor,
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildLatestActivities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'أحدث النشاطات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                // الانتقال إلى سجل النشاطات
              },
              icon: const Icon(Icons.history, size: 16),
              label: const Text('عرض الكل'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppTheme.textMedium.withOpacity(0.2)),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getRandomActivityColor(index),
                  child: Icon(
                    _getActivityIcon(index),
                    color: AppTheme.cardColor,
                    size: 20,
                  ),
                ),
                title: Text(_getActivityTitle(index)),
                subtitle: Text(_getActivityTime(index)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // عرض تفاصيل النشاط
                },
              );
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'إجراءات سريعة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.person_add,
                label: 'إضافة مشرف',
                color: AppTheme.primaryColor,
                onTap: () {
                  // إضافة مشرف جديد
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                icon: Icons.settings,
                label: 'إعدادات النظام',
                color: AppTheme.successColor,
                onTap: () {
                  // الانتقال إلى إعدادات النظام
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.campaign,
                label: 'إرسال إشعار',
                color: AppTheme.warningColor,
                onTap: () {
                  // إرسال إشعار للمستخدمين
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                icon: Icons.description,
                label: 'إنشاء تقرير',
                color: AppTheme.informationColor,
                onTap: () {
                  // إنشاء تقرير جديد
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // دوال مساعدة
  Color _getRandomActivityColor(int index) {
    final colors = [
      AppTheme.primaryColor,
      AppTheme.successColor,
      AppTheme.warningColor,
      AppTheme.informationColor,
      AppTheme.errorColor,
    ];
    return colors[index % colors.length];
  }
  
  IconData _getActivityIcon(int index) {
    final icons = [
      Icons.login,
      Icons.person_add,
      Icons.engineering,
      Icons.description,
      Icons.pending_actions,
    ];
    return icons[index % icons.length];
  }
  
  String _getActivityTitle(int index) {
    final activities = [
      'تسجيل دخول مشرف جديد',
      'إضافة حرفي جديد',
      'تحديث بيانات عميل',
      'إنشاء تقرير أسبوعي',
      'إكمال طلب #1234',
    ];
    return activities[index % activities.length];
  }
  
  String _getActivityTime(int index) {
    final times = [
      'منذ 5 دقائق',
      'منذ 10 دقائق',
      'منذ 30 دقيقة',
      'منذ ساعة',
      'منذ ساعتين',
    ];
    return times[index % times.length];
  }
} 