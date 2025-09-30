import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/animations/fade_slide_animation.dart';
import '../../domain/models/order_model.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import '../widgets/order_list_item.dart';
import '../widgets/custom_tab_bar.dart';
import '../widgets/empty_orders_view.dart';
import '../widgets/pull_to_refresh.dart';
import 'create_order_page.dart';
import 'order_details_page.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class OrdersListPage extends StatefulWidget {
  const OrdersListPage({Key? key}) : super(key: key);

  @override
  State<OrdersListPage> createState() => _OrdersListPageState();
}

class _OrdersListPageState extends State<OrdersListPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isWorker = false;
  bool _isLoading = false;
  String? _currentUserId;
  
  // حالات الطلبات لعلامات التبويب
  final List<String?> _tabFilters = [
    null, // الكل
    'active', // جاري
    'completed', // مكتمل
  ];

  final List<String> _tabNames = [
    'الكل',
    'جاري',
    'مكتمل',
  ];

  // متغير للتحكم في أنيميشن العناصر
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabChange);
    
    // التحقق من نوع المستخدم
    _checkUserType();
    
    // تحميل الطلبات
    _loadOrders();
  }
  
  void _checkUserType() {
    final authState = context.read<AuthCubit>().state;
    if (authState.isAuthenticated && authState.user != null) {
      setState(() {
        _isWorker = authState.user!.isWorker ?? false;
        _currentUserId = authState.user!.id;
      });
    }
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      _loadOrders();
      // إعادة تعيين متغير التحميل الأول عند تغيير التبويب
      setState(() {
        _isFirstLoad = true;
      });
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  void _loadOrders() {
    if (_currentUserId == null) return;
    
    final selectedTab = _tabFilters[_tabController.index];
    
    if (_isWorker) {
      // تحميل طلبات الصنايعي
      context.read<OrderCubit>().getOrdersByWorkerId(_currentUserId!, status: selectedTab);
    } else {
      // تحميل طلبات العميل
      context.read<OrderCubit>().getOrdersByClientId(_currentUserId!, status: selectedTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // إضافة مساحة افتراضية صغيرة جداً للأمان
          SizedBox(height: MediaQuery.of(context).padding.top),
          // عنوان الصفحة مع أنيميشن
          _buildPageHeader(),
          // شريط التاب بتصميم محسن
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: CustomTabBar(
              controller: _tabController,
              tabs: _tabNames,
              onTabChange: (index) {
                setState(() {});
              },
            ),
          ),
          // محتوى الطلبات
          Expanded(
            child: BlocConsumer<OrderCubit, OrderState>(
              listener: (context, state) {
                if (state.status == OrderStateStatus.completed || 
                    state.status == OrderStateStatus.cancelled || 
                    state.status == OrderStateStatus.rejected) {
                  // بعد أي تغيير في حالة الطلب، نقوم بإعادة تحميل الطلبات
                  _loadOrders();
                  
                  // عرض رسالة للمستخدم
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('تم تحديث حالة الطلب بنجاح'),
                      backgroundColor: AppTheme.successColor,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      margin: const EdgeInsets.all(10),
                      action: SnackBarAction(
                        label: 'حسناً',
                        textColor: Colors.white,
                        onPressed: () {},
                      ),
                    ),
                  );
                }
              },
              builder: (context, state) {
                _isLoading = state.status == OrderStateStatus.loading;
                
                // التحقق من حالة المصادقة
                return BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, authState) {
                    if (!authState.isAuthenticated) {
                      return _buildUnauthenticatedView();
                    }
                    
                    // عرض الطلبات
                    if (_isFirstLoad && !_isLoading && state.orders.isNotEmpty) {
                      // تعيين متغير التحميل الأول بعد تحميل البيانات
                      Future.delayed(Duration.zero, () {
                        if (mounted) {
                          setState(() {
                            _isFirstLoad = false;
                          });
                        }
                      });
                    }
                    
                    return _buildOrdersList(state);
                  },
                );
              },
            ),
          ),
        ],
      ),
      // زر إنشاء طلب جديد (ظاهر فقط للعملاء)
      floatingActionButton: !_isWorker 
          ? FadeSlideAnimation(
              index: 0,
              isVertical: false,
              child: FloatingActionButton.extended(
                onPressed: _createNewOrder,
                backgroundColor: AppTheme.primaryColor,
                elevation: 4,
                icon: const Icon(Icons.add, size: 20),
                label: const Text(
                  'طلب جديد',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  // إضافة عنوان الصفحة بتصميم جذاب
  Widget _buildPageHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              color: AppTheme.primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الطلبات',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                _isWorker ? 'إدارة طلبات العملاء' : 'تتبع طلباتك',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList(OrderState state) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'جاري تحميل الطلبات...',
              style: TextStyle(
                color: AppTheme.textMedium,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    
    if (state.orders.isEmpty) {
      return _buildEmptyListView();
    }
    
    return CustomRefreshIndicator(
      onRefresh: () async {
        _loadOrders();
      },
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: state.orders.length,
        itemBuilder: (context, index) {
          final order = state.orders[index];
          // إضافة تأخير للأنيميشن
          return AnimatedOpacity(
            opacity: _isFirstLoad ? 0 : 1,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            child: AnimatedPadding(
              padding: EdgeInsets.only(top: _isFirstLoad ? 20 : 0),
              duration: Duration(milliseconds: 500 + (index * 100)),
              curve: Curves.easeOutQuart,
              child: OrderListItem(
                order: order,
                isWorker: _isWorker,
                index: index,
                onTap: () => _navigateToOrderDetails(order.id),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyListView() {
    final String title = _isWorker 
        ? 'لا توجد طلبات متاحة'
        : 'لم تقم بإنشاء أي طلبات بعد';
    
    final String message = _isWorker 
        ? 'ستظهر الطلبات هنا عندما يطلب العملاء خدماتك'
        : 'اطلب خدمة جديدة من الصنايعية المتاحين لك';
    
    final IconData icon = _isWorker 
        ? Icons.engineering 
        : Icons.shopping_cart;

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: FadeSlideAnimation(
          index: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 60,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMedium,
                ),
                textAlign: TextAlign.center,
              ),
              if (!_isWorker) ...[
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _createNewOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'إنشاء طلب جديد',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnauthenticatedView() {
    return Center(
      child: FadeSlideAnimation(
        index: 0,
        child: EmptyOrdersView(
          title: 'يجب تسجيل الدخول لعرض الطلبات',
          message: 'سجل دخولك أو أنشئ حساباً جديداً للاستمرار',
          icon: Icons.lock_outline,
          buttonText: 'تسجيل الدخول',
          onButtonPressed: () {
            Navigator.pushNamed(context, '/login');
          },
        ),
      ),
    );
  }

  void _navigateToOrderDetails(String orderId) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => 
          OrderDetailsPage(orderId: orderId),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    ).then((_) {
      // إعادة تحميل الطلبات عند العودة من صفحة التفاصيل
      _loadOrders();
    });
  }

  void _createNewOrder() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => 
          const CreateOrderPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    ).then((success) {
      if (success == true) {
        // إعادة تحميل الطلبات بعد إنشاء طلب جديد
        _loadOrders();
        // تبديل إلى التبويب "قيد الانتظار"
        _tabController.animateTo(1);
      }
    });
  }
} 