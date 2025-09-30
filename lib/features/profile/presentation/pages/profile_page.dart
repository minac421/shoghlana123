import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_card.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../auth/domain/entities/auth_user.dart';
import 'edit_profile_page.dart';
import 'help_support_page.dart';
import 'address_list_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isFirstLoad = true;

  // بيانات مستخدم للاختبار فقط - للتطوير
  final bool _testMode = true;

  // بيانات وهمية للصنايعية المفضلين - للتطوير والاختبار
  final List<Map<String, dynamic>> _favoriteWorkers = [
    {
      'name': 'أحمد محمد',
      'service': 'سباكة',
      'rating': 4.8,
      'orders': 127,
      'responseTime': '15 دقيقة',
      'icon': Icons.plumbing,
      'color': AppTheme.primaryColor,
      'isOnline': true,
    },
    {
      'name': 'محمود علي',
      'service': 'كهرباء',
      'rating': 4.5,
      'orders': 89,
      'responseTime': '20 دقيقة',
      'icon': Icons.electrical_services,
      'color': AppTheme.accentColor,
      'isOnline': true,
    },
    {
      'name': 'خالد حسن',
      'service': 'دهان',
      'rating': 4.9,
      'orders': 156,
      'responseTime': '10 دقيقة',
      'icon': Icons.format_paint,
      'color': AppTheme.successColor,
      'isOnline': false,
    },
    {
      'name': 'عبدالله سالم',
      'service': 'تكييف',
      'rating': 4.7,
      'orders': 98,
      'responseTime': '25 دقيقة',
      'icon': Icons.ac_unit,
      'color': Colors.lightBlue,
      'isOnline': true,
    },
  ];

  UserModel get _testUser => const UserModel(
        id: 'test_id',
        name: 'مستخدم تجريبي',
        email: 'test@example.com',
        phone: '01234567890',
        type: UserType.client,
      );

  @override
  void initState() {
    super.initState();
    // إنشاء متحكم الأنيميشن
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();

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
      body: Column(
        children: [
          // إضافة مساحة افتراضية صغيرة جداً للأمان
          SizedBox(height: MediaQuery.of(context).padding.top),
          // عنوان الصفحة مع أنيميشن
          _buildPageHeader(),
          // محتوى الصفحة
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: BlocBuilder<AuthCubit, AuthState>(
                buildWhen: (previous, current) =>
                    previous.isAuthenticated != current.isAuthenticated ||
                    previous.user != current.user,
                builder: (context, state) {
                  // وضع الاختبار - عرض واجهة المستخدم المسجل بدون تسجيل دخول
                  if (_testMode) {
                    return _buildAuthenticatedView(context, _testUser);
                  }

                  if (!state.isAuthenticated) {
                    return _buildUnauthenticatedView(context);
                  }

                  return _buildAuthenticatedViewFromAuthUser(
                      context, state.user);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // إضافة عنوان الصفحة بتصميم محسن للموبايل
  Widget _buildPageHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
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
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text(
            'الملف الشخصي',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.cardColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              onPressed: () {
                // زر الإعدادات
              },
              icon: const Icon(
                Icons.settings_rounded,
                color: Colors.white,
                size: 18,
              ),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnauthenticatedView(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24.0),
        child: FadeTransition(
          opacity: _animationController,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOutCubic,
            )),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.account_circle,
                    size: 80,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'يجب تسجيل الدخول لعرض الملف الشخصي',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'سجل دخولك للوصول إلى ملفك الشخصي وإدارة حسابك',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMedium,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                UnifiedButton(
                  text: 'تسجيل الدخول',
                  onPressed: () {
                    Navigator.pushNamed(context, '/login');
                  },
                  type: ButtonType.primary,
                  size: ButtonSize.large,
                ),
                const SizedBox(height: 16),
                UnifiedButton(
                  text: 'إنشاء حساب',
                  onPressed: () {
                    Navigator.pushNamed(context, '/register');
                  },
                  type: ButtonType.outlined,
                  size: ButtonSize.large,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // طريقة مساعدة لإنشاء UserModel من AuthUser
  UserModel? _convertAuthUserToUserModel(AuthUser? authUser) {
    if (authUser == null) return null;

    return UserModel(
      id: authUser.id,
      name: authUser.name,
      email: authUser.email,
      phone: authUser.phone,
      imageUrl: authUser.profileImage,
      type: _getUserTypeFromString(authUser.type),
    );
  }

  // تحويل النوع من سلسلة نصية إلى UserType
  UserType _getUserTypeFromString(String type) {
    switch (type) {
      case 'client':
        return UserType.client;
      case 'worker':
        return UserType.worker;
      case 'delivery':
        return UserType.delivery;
      case 'admin':
        return UserType.admin;
      case 'super_admin':
        return UserType.super_admin;
      default:
        return UserType.client;
    }
  }

  // استخدام AuthUser مباشرة وتحويله إلى UserModel
  Widget _buildAuthenticatedViewFromAuthUser(
      BuildContext context, AuthUser? authUser) {
    final user = _convertAuthUserToUserModel(authUser);
    return _buildAuthenticatedView(context, user);
  }

  Widget _buildAuthenticatedView(BuildContext context, UserModel? user) {
    if (user == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        // تحديث بيانات المستخدم
        context.read<AuthCubit>().getUserProfile();
      },
      color: AppTheme.primaryColor,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 16),

            // معلومات الملف الشخصي
            _buildProfileHeader(user),
            const SizedBox(height: 20),

            // قائمة الملف الشخصي
            ..._buildProfileMenuItems(context, user),
            const SizedBox(height: 16),

            // زر تسجيل الخروج محسن للموبايل
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 16, bottom: 24),
              child: ElevatedButton.icon(
                onPressed: () {
                  _showLogoutConfirmationDialog(context);
                },
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.red.shade200, width: 1),
                  ),
                  elevation: 0,
                ),
              ),
            ),

            // مساحة إضافية في الأسفل
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    return UnifiedCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // صورة الملف الشخصي مصغرة
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.deepBlue,
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: user.imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: Image.network(
                      user.imageUrl!,
                      fit: BoxFit.cover,
                    ),
                  )
                : const Icon(
                    Icons.person_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
          ),
          const SizedBox(height: 16),

          // اسم المستخدم
          Text(
            user.name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),

          // رقم الهاتف فقط
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.phone_rounded,
                size: 16,
                color: AppTheme.textMedium,
              ),
              const SizedBox(width: 8),
              Text(
                user.phone,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // زر تعديل الملف الشخصي محسن للموبايل
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditProfilePage(user: user),
                  ),
                );
              },
              icon: const Icon(Icons.edit_rounded, size: 20),
              label: const Text(
                'تعديل الملف الشخصي',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.cardColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildProfileMenuItems(BuildContext context, UserModel user) {
    final List<Map<String, dynamic>> menuItems = [
      {
        'icon': Icons.history,
        'title': 'سجل الطلبات',
        'subtitle': 'عرض جميع طلباتك السابقة',
        'onTap': () {
          Navigator.pushNamed(context, '/orders');
        },
      },
      {
        'icon': Icons.favorite,
        'title': 'الصنايعية المفضلين',
        'subtitle': 'الصنايعية المحفوظين في قائمتك',
        'onTap': () {
          _showFavoriteWorkersPage(context);
        },
      },
      {
        'icon': Icons.location_on_outlined,
        'title': 'عناويني',
        'subtitle': 'إدارة عناوين التوصيل',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddressListPage(),
            ),
          );
        },
      },
      {
        'icon': Icons.help_outline,
        'title': 'المساعدة والدعم',
        'subtitle': 'الأسئلة الشائعة والتواصل معنا',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const HelpSupportPage(),
            ),
          );
        },
      },
      {
        'icon': Icons.payment_outlined,
        'title': 'طرق الدفع',
        'subtitle': 'إدارة بطاقات الدفع',
        'onTap': () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('سيتم إضافة صفحة طرق الدفع قريباً'),
            ),
          );
        },
      },
      {
        'icon': Icons.privacy_tip_outlined,
        'title': 'الخصوصية والأمان',
        'subtitle': 'إعدادات الخصوصية وأمان الحساب',
        'onTap': () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('سيتم إضافة صفحة الخصوصية والأمان قريباً'),
            ),
          );
        },
      },
    ];

    return List.generate(
      menuItems.length,
      (index) => _ProfileMenuItem(
        icon: menuItems[index]['icon'],
        title: menuItems[index]['title'],
        subtitle: menuItems[index]['subtitle'],
        onTap: menuItems[index]['onTap'],
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.all(28),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // أيقونة تسجيل الخروج
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.logout_rounded,
                color: Colors.red.shade600,
                size: 32,
              ),
            ),
            const SizedBox(height: 24),

            // العنوان
            const Text(
              'تسجيل الخروج',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // الرسالة
            Text(
              'هل أنت متأكد من رغبتك في تسجيل الخروج من حسابك؟',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.textMedium,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),

            // الأزرار
            Row(
              children: [
                // زر الإلغاء
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: AppTheme.textMedium),
                    ),
                    child: Text(
                      'إلغاء',
                      style: TextStyle(
                        color: AppTheme.textMedium,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // زر التأكيد
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.read<AuthCubit>().logout();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFavoriteWorkersPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppBar(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            title: const Text('الصنايعية المفضلين'),
            elevation: 0,
          ),
          body: _favoriteWorkers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 80,
                        color: AppTheme.textMedium,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد صنايعية مفضلين',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'اضغط على القلب بجانب أي صنايعي لإضافته للمفضلين',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textMedium,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _favoriteWorkers.length,
                  itemBuilder: (context, index) {
                    final worker = _favoriteWorkers[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.textDark.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: worker['color']!.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              worker['icon'] as IconData,
                              color: worker['color'] as Color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        worker['name'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: AppTheme.textDark,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: worker['isOnline']
                                            ? AppTheme.successColor
                                            : AppTheme.textMedium,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  worker['service'],
                                  style: TextStyle(
                                    color: AppTheme.textMedium,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${worker['rating']}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(
                                      Icons.assignment_turned_in,
                                      color: AppTheme.primaryColor,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${worker['orders']} طلب',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              IconButton(
                                onPressed: () {
                                  // حذف من المفضلين
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          'تم حذف ${worker['name']} من المفضلين'),
                                      backgroundColor: AppTheme.errorColor,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.favorite,
                                  color: AppTheme.errorColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: () {
                                  // التواصل مع الصنايعي
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content:
                                          Text('التواصل مع ${worker['name']}'),
                                      backgroundColor: AppTheme.primaryColor,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'تواصل',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: AppTheme.textDark,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: AppTheme.textMedium,
                          fontSize: 14,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppTheme.textMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
