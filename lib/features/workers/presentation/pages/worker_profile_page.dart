import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'worker_earnings_dashboard_page.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_card.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../auth/domain/entities/auth_user.dart';
import 'nearby_orders_map_page.dart';

class WorkerProfilePage extends StatefulWidget {
  const WorkerProfilePage({super.key});

  @override
  State<WorkerProfilePage> createState() => _WorkerProfilePageState();
}

class _WorkerProfilePageState extends State<WorkerProfilePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    // إنشاء متحكم الأنيميشن
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // إنشاء الأنيميشن
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward();

    // جلب بيانات المستخدم عند فتح الصفحة
    Future.microtask(() {
      if (mounted) {
        context.read<AuthCubit>().getUserProfile();
      }
    });

    // تعيين متغير التحميل الأول بعد تحميل البيانات
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isFirstLoad = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          // إضافة رسائل تشخيصية
          print('🔍 WorkerProfilePage Debug - Auth State:');
          print('  - Status: ${state.status}');
          print('  - User: ${state.user != null ? "Found" : "Null"}');
          if (state.user != null) {
            print('  - User ID: ${state.user!.id}');
            print('  - User Name: ${state.user!.name}');
            print('  - User Type: ${state.user!.type}');
          }
          print('  - Error: ${state.errorMessage}');

          if (state.status == AuthStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // إذا كان المستخدم موجود، اعرض الواجهة حتى لو كانت الحالة error
          if (state.user != null) {
            return SafeArea(
              child: Column(
                children: [
                  _buildPageHeader(),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: _buildAuthenticatedView(context, state.user!),
                    ),
                  ),
                ],
              ),
            );
          }

          // في حالة عدم وجود مستخدم
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppTheme.errorColor,
                ),
                const SizedBox(height: 16),
                Text(
                  state.errorMessage ?? 'حدث خطأ في تحميل البيانات',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textMedium,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                UnifiedButton(
                  text: 'إعادة المحاولة',
                  onPressed: () {
                    print('🔍 WorkerProfilePage Debug - Retry button pressed');
                    context.read<AuthCubit>().checkAuthStatus();
                  },
                  type: ButtonType.primary,
                  size: ButtonSize.medium,
                  fullWidth: false,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPageHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryColor,
            AppTheme.deepBlue,
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: AppTheme.cardColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.person_rounded,
              color: AppTheme.cardColor,
              size: 24,
            ),
          ),
          Column(
            children: [
              Text(
                'الملف الشخصي',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.cardColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'إدارة حسابك الشخصي',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.cardColor.withOpacity(0.9),
                ),
              ),
            ],
          ),
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: AppTheme.cardColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: () {
                // زر الإعدادات
              },
              icon: Icon(
                Icons.settings_rounded,
                color: AppTheme.cardColor,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthenticatedView(BuildContext context, AuthUser user) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<AuthCubit>().getUserProfile();
      },
      color: AppTheme.primaryColor,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 8),
            AnimatedOpacity(
              opacity: 1,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              child: AnimatedPadding(
                padding: const EdgeInsets.only(top: 0),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutQuart,
                child: _buildProfileHeader(user),
              ),
            ),
            const SizedBox(height: 16),
            _buildProfileMenuItems(context),
            const SizedBox(height: 16),
            Container(
              height: 1,
              color: AppTheme.errorColor.withOpacity(0.5),
              margin: const EdgeInsets.symmetric(vertical: 8),
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 20, bottom: 32),
              child: UnifiedButton(
                text: 'تسجيل الخروج',
                icon: Icons.logout_rounded,
                onPressed: () {
                  _showLogoutConfirmationDialog(context);
                },
                type: ButtonType.danger,
                size: ButtonSize.large,
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // قسم الرأس - معلومات الملف الشخصي الأساسية
  Widget _buildProfileHeader(AuthUser user) {
    // استخراج البيانات الإضافية
    final additionalInfo = user.additionalInfo ?? {};
    final workType = additionalInfo['workType'] ?? 'صنايعي';
    final rating = additionalInfo['rating'] ?? 0.0;
    final jobsCompleted = additionalInfo['jobsCompleted'] ?? 0;
    final address = user.address ?? 'غير محدد';

    return UnifiedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor,
                      AppTheme.deepBlue,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.transparent,
                  backgroundImage: user.profileImage != null
                      ? NetworkImage(user.profileImage!)
                      : null,
                  child: user.profileImage == null
                      ? Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : 'ع',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.backgroundColor,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            user.name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
            ),
            child: Text(
              '$workType محترف',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                _buildStatItem(rating.toString(), 'التقييم', Icons.star,
                    AppTheme.warningColor),
                Container(
                  width: 1,
                  height: 50,
                  color: AppTheme.dividerColor,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                _buildStatItem(jobsCompleted.toString(), 'المهام',
                    Icons.task_alt, AppTheme.successColor),
                Container(
                  width: 1,
                  height: 50,
                  color: AppTheme.dividerColor,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                _buildStatItem(address, 'المنطقة', Icons.location_on,
                    AppTheme.primaryColor),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: UnifiedButton(
              text: 'تعديل الملف الشخصي',
              icon: Icons.edit_rounded,
              onPressed: () {
                // تعديل الملف الشخصي للعامل
              },
              type: ButtonType.primary,
              size: ButtonSize.large,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 22,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textMedium,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileMenuItems(BuildContext context) {
    return Column(
      children: [
        _ProfileMenuItem(
          icon: Icons.work_history,
          title: 'سجل الأعمال',
          subtitle: 'عرض تاريخ الأعمال المكتملة',
          onTap: () {
            // التنقل إلى سجل الأعمال
          },
        ),
        _ProfileMenuItem(
          icon: Icons.map,
          title: 'عرض الطلبات القريبة',
          subtitle: 'البحث عن طلبات في منطقتك',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NearbyOrdersMapPage(),
              ),
            );
          },
        ),
        _ProfileMenuItem(
          icon: Icons.location_city,
          title: 'منطقة الخدمة',
          subtitle: 'تحديد نطاق عملك',
          onTap: () {
            // التنقل إلى إعدادات منطقة الخدمة
          },
        ),
        _ProfileMenuItem(
          icon: Icons.star_rate,
          title: 'التقييمات والمراجعات',
          subtitle: 'عرض تقييمات العملاء',
          onTap: () {
            // التنقل إلى صفحة التقييمات
          },
        ),
        _ProfileMenuItem(
          icon: Icons.account_balance_wallet,
          title: 'الأرباح والمدفوعات',
          subtitle: 'تتبع أرباحك ومدفوعاتك',
          onTap: () {
            // التنقل إلى صفحة الأرباح
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WorkerEarningsDashboardPage(
                  workerId: context.read<AuthCubit>().state.user!.id,
                ),
              ),
            );
          },
        ),
        _ProfileMenuItem(
          icon: Icons.help_center,
          title: 'المساعدة والدعم',
          subtitle: 'احصل على المساعدة',
          onTap: () {
            // التنقل إلى صفحة المساعدة
          },
        ),
      ],
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.all(24),
          title: Text(
            'تأكيد تسجيل الخروج',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
            textAlign: TextAlign.center,
          ),
          content: Text(
            'هل أنت متأكد من أنك تريد تسجيل الخروج من التطبيق؟',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.textMedium,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: AppTheme.dividerColor),
                      ),
                    ),
                    child: Text(
                      'إلغاء',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.read<AuthCubit>().logout();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.15),
                    AppTheme.primaryColor.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppTheme.primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMedium,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.textMedium,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
