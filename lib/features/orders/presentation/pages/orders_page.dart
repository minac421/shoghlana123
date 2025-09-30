import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/animations/fade_slide_animation.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import '../../domain/models/order_model.dart';
import '../widgets/order_list_item.dart';
import '../widgets/order_status_badge.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // جلب الطلبات عند تحميل الصفحة إذا كان المستخدم مسجل
    final authState = context.read<AuthCubit>().state;
    if (authState.isAuthenticated) {
      _loadOrders();
      // تفعيل Realtime للعميل لتحديث القائمة تلقائيًا
      context.read<OrderCubit>().startOrdersRealtime(authState.user!.id);
    }
  }

  void _loadOrders() {
    final orderCubit = context.read<OrderCubit>();
    final authState = context.read<AuthCubit>().state;

    if (authState.user != null) {
      // نستخدم OrderCubit لتحميل الطلبات
      orderCubit.getOrdersByClientId(authState.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (previous, current) =>
          previous.isAuthenticated != current.isAuthenticated,
      builder: (context, state) {
        if (!state.isAuthenticated) {
          return _buildUnauthenticatedView();
        }

        return _buildAuthenticatedView();
      },
    );
  }

  Widget _buildUnauthenticatedView() {
    return Center(
      child: FadeSlideAnimation(
        index: 0,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.receipt_long,
                size: 80,
                color: AppTheme.primaryColor.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'يجب تسجيل الدخول لعرض طلباتك',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'سجل دخولك للوصول إلى جميع طلباتك السابقة والحالية',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMedium,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                icon: const Icon(Icons.login),
                label: const Text('تسجيل الدخول'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthenticatedView() {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // تبويبات التصفية
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: AppTheme.primaryColor,
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppTheme.textMedium,
                tabs: const [
                  Tab(text: 'الكل'),
                  Tab(text: 'جاري'),
                  Tab(text: 'مكتمل'),
                ],
              ),
            ),

            // إعلان Banner
            _buildBannerAd(),
            const SizedBox(height: 8),

            // محتوى التبويب
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOrdersList(status: null),
                  _buildOrdersList(status: OrderStatus.active),
                  _buildOrdersList(status: OrderStatus.completed),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/create-order');
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }



  Widget _buildOrdersList({OrderStatus? status}) {
    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) {
        if (state.status == OrderStateStatus.loading) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
          );
        }

        if (state.status == OrderStateStatus.error) {
          return Center(
            child: FadeSlideAnimation(
              index: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage ?? 'حدث خطأ أثناء تحميل الطلبات',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _loadOrders,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.refresh),
                      label: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // ترتيب الطلبات بالأحدث أولًا
        final List<OrderModel> sorted = [...state.orders]
          ..sort((a, b) => b.date.compareTo(a.date));

        // تصفية الطلبات حسب التبويب
        List<OrderModel> filteredOrders;
        if (status == null) {
          filteredOrders = sorted;
        } else if (status == OrderStatus.active) {
          // تبويب "جاري" يعرض الحالات الجارية كلها (active/priceAgreed/negotiating)
          filteredOrders = sorted.where((o) => o.isOngoing).toList();
        } else if (status == OrderStatus.completed) {
          // تبويب "مكتمل" يعرض المكتملة والمدفوعة
          filteredOrders = sorted.where((o) => o.isFinished).toList();
        } else {
          filteredOrders = sorted.where((o) => o.status == status).toList();
        }

        if (filteredOrders.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    status == OrderStatus.active
                        ? "لا توجد طلبات جارية"
                        : status == OrderStatus.completed
                            ? "لا توجد طلبات مكتملة"
                            : "لم تقم بإنشاء أي طلبات بعد",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMedium,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "اطلب خدمة جديدة من الصنايعية المتاحين لك",
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textMedium,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            _loadOrders();
          },
          color: AppTheme.primaryColor,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredOrders.length,
            itemBuilder: (context, index) {
              final order = filteredOrders[index];
              return OrderListItem(
                order: order,
                index: index,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/order-details/${order.id}',
                  );
                },
              );
            },
          ),
        );
      },
    );
  }









  // إعلان Banner
  Widget _buildBannerAd() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 10,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  'إعلان',
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          AdBannerWidget(
            adSize: AdSize.banner,
            margin: const EdgeInsets.symmetric(vertical: 4),
          ),
        ],
      ),
    );
  }
}
