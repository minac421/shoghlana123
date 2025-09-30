import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:badges/badges.dart' as badges; // مُعطل مؤقتاً
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../orders/presentation/pages/orders_list_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../../notifications/presentation/cubit/notification_cubit.dart';
import '../../../notifications/presentation/cubit/notification_state.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../chat/presentation/pages/chats_page.dart';
import '../pages/service_search_delegate.dart';
import '../../../orders/presentation/pages/create_order_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  final List<Widget> _pages = [
    const HomePage(),
    const OrdersListPage(),
    const ChatsPage(),
    const ProfilePage(),
  ];

  // قائمة الخدمات للبحث
  final List<Map<String, dynamic>> _allServices = [
    {'icon': Icons.plumbing, 'title': 'سباكة', 'color': AppTheme.primaryColor},
    {
      'icon': Icons.electrical_services,
      'title': 'كهرباء',
      'color': AppTheme.accentColor
    },
    {'icon': Icons.carpenter, 'title': 'نجارة', 'color': Colors.brown},
    {
      'icon': Icons.format_paint,
      'title': 'دهان',
      'color': AppTheme.successColor
    },
    {'icon': Icons.bubble_chart, 'title': 'سيراميك', 'color': Colors.indigo},
    {'icon': Icons.ac_unit, 'title': 'تكييف', 'color': Colors.lightBlue},
    {
      'icon': Icons.phone_android,
      'title': 'صيانة موبايل',
      'color': Colors.teal
    },
    {
      'icon': Icons.computer,
      'title': 'صيانة كمبيوتر',
      'color': AppTheme.informationColor
    },
    {
      'icon': Icons.car_repair,
      'title': 'ميكانيكا',
      'color': AppTheme.warningColor
    },
  ];

  @override
  void initState() {
    super.initState();
    // إعداد الأنيميشن
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    );

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
    ));

    // تشغيل الأنيميشن بعد بناء الواجهة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });

    // جلب عدد الإشعارات غير المقروءة عند بدء التطبيق
    context.read<NotificationCubit>().refreshUnreadCount();

    // تحميل بيانات المستخدم إذا لم تكن محملة
    final authState = context.read<AuthCubit>().state;
    if (authState.isAuthenticated && authState.user == null) {
      context.read<AuthCubit>().getUserProfile();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // شريط العنوان سيكون مرئيًا فقط في الصفحة الرئيسية (المؤشر 0)
      appBar: _currentIndex == 0 ? _buildAppBar() : null,
      body: IndexedStack(
        index: _currentIndex,
        sizing: StackFit.expand,
        children: _pages,
      ),
      backgroundColor: AppTheme.backgroundColor,
      bottomNavigationBar: _buildBottomNavigationBar(),
      // إضافة زر عائم مركزي مع أنيميشن
      floatingActionButton:
          _currentIndex == 0 ? _buildFloatingActionButton() : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      extendBody: true, // جعل المحتوى يمتد خلف شريط التنقل السفلي
    );
  }

  Widget _buildFloatingActionButton() {
    // استخدام أنيميشن للزر
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Container(
              margin: const EdgeInsets.only(
                  bottom: 5), // تخفيض الهامش أكثر للوصول للموضع المثالي
              height: 60, // تعديل حجم الزر
              width: 180, // تعديل عرض الزر
              child: FittedBox(
                child: FloatingActionButton.extended(
                  elevation: 6,
                  backgroundColor: AppTheme.primaryColor,
                  onPressed: () {
                    // إضافة أنيميشن عند الضغط
                    _animationController.reset();
                    _animationController.forward();

                    // التحقق من حالة المصادقة
                    final authState = context.read<AuthCubit>().state;
                    if (authState.isAuthenticated) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CreateOrderPage(),
                        ),
                      );
                    } else {
                      _showLoginRequiredDialog(context);
                    }
                  },
                  label: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.handyman, color: AppTheme.cardColor, size: 22),
                      const SizedBox(width: 8),
                      const Text(
                        'اطلب صنايعي',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.login, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            const Text('تسجيل الدخول مطلوب'),
          ],
        ),
        content: const Text(
          'يجب تسجيل الدخول أو إنشاء حساب جديد لطلب خدمة',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: AppTheme.cardColor,
            ),
            child: const Text('تسجيل الدخول'),
          ),
        ],
      ),
    );
  }

  // عند تغيير الصفحة، نعيد تشغيل الأنيميشن إذا كانت الصفحة الرئيسية
  void _onTabChanged(int index) {
    setState(() {
      _currentIndex = index;
      if (index == 0) {
        _animationController.reset();
        _animationController.forward();
      }
    });
  }

  AppBar _buildAppBar() {
    String title;
    switch (_currentIndex) {
      case 0:
        title = 'شغلانة';
        break;
      case 1:
        title = 'الطلبات';
        break;
      case 2:
        title = 'المحادثات';
        break;
      case 3:
        title = 'حسابي';
        break;
      default:
        title = '';
    }

    if (_currentIndex != 0) {
      return AppBar(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppTheme.cardColor,
      );
    }

    // الرئيسية - عرض مخصص بتصميم عصري
    return AppBar(
      automaticallyImplyLeading: false, // إزالة زر العودة
      titleSpacing: 0,
      title: Container(
        margin: const EdgeInsets.only(right: 16.0), // مسافة مناسبة للموبايل
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end, // محاذاة لليمين
          mainAxisSize: MainAxisSize.min,
          children: [
            // شعار شغلانة - تصميم minimal وأنيق للموبايل
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
      ),
      centerTitle: false, // عدم توسيط العنوان
      elevation: 0,
      backgroundColor: AppTheme.cardColor,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: _buildSearchBar(),
            ),
          ],
        ),
      ),
      actions: [
        BlocBuilder<NotificationCubit, NotificationState>(
          buildWhen: (previous, current) =>
              previous.unreadCount != current.unreadCount,
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: _buildNotificationButton(state.unreadCount),
            );
          },
        ),
      ],
    );
  }

  // مكون جديد لشريط البحث بتصميم مدمج للموبايل
  Widget _buildSearchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.dividerColor),
        boxShadow: [
          BoxShadow(
            color: AppTheme.textDark.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            showSearch(
              context: context,
              delegate: ServiceSearchDelegate(_allServices),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ابحث عن خدمة أو صنايعي...',
                    style: TextStyle(
                      color: AppTheme.textMedium,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'بحث',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // زر الإشعارات بتصميم عصري
  Widget _buildNotificationButton(int unreadCount) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsPage(),
                ),
              );
            },
            icon: Icon(
              Icons.notifications_outlined,
              color: AppTheme.primaryColor,
              size: 26,
            ),
            splashColor: AppTheme.primaryColor.withOpacity(0.2),
            splashRadius: 28,
          ),
        ),
        if (unreadCount > 0)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.errorColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              child: Text(
                unreadCount > 9 ? '9+' : '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  // شريط التنقل السفلي بتصميم عصري
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap:
              _onTabChanged, // استخدام الدالة المحدثة لتفعيل الأنيميشن عند التبديل
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppTheme.cardColor,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: AppTheme.textMedium,
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          elevation: 0,
          items: [
            _buildBottomNavigationBarItem(
              icon: Icons.home_rounded,
              activeIcon: Icons.home_rounded,
              label: 'الرئيسية',
            ),
            _buildBottomNavigationBarItem(
              icon: Icons.receipt_long_outlined,
              activeIcon: Icons.receipt_long,
              label: 'الطلبات',
            ),
            _buildBottomNavigationBarItem(
              icon: Icons.chat_bubble_outline_rounded,
              activeIcon: Icons.chat_bubble_rounded,
              label: 'المحادثات',
            ),
            _buildBottomNavigationBarItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }

  // مكون جديد لتنسيق عناصر شريط التنقل السفلي
  BottomNavigationBarItem _buildBottomNavigationBarItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    return BottomNavigationBarItem(
      icon: Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: Icon(icon, size: 24),
      ),
      activeIcon: Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            activeIcon,
            size: 24,
            color: AppTheme.primaryColor,
          ),
        ),
      ),
      label: label,
    );
  }
}

// صفحة مؤقتة للإشعارات
class EmptyNotificationsPage extends StatelessWidget {
  const EmptyNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد إشعارات حاليًا',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ستظهر هنا إشعارات الطلبات والتنبيهات المهمة',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
