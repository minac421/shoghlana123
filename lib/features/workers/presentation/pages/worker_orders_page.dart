import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/animations/fade_slide_animation.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../injection_container.dart' as di;
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../domain/models/worker_active_order_model.dart';
import '../../domain/models/worker_request_model.dart';
import '../cubit/worker_cubit.dart';
import '../cubit/worker_state.dart';
import '../../../orders/presentation/widgets/custom_tab_bar.dart';
import '../../../orders/presentation/widgets/pull_to_refresh.dart';
// import '../../../orders/presentation/cubit/order_cubit.dart';
// import '../../../orders/presentation/cubit/order_state.dart';
// import '../../../orders/domain/models/order_model.dart';
import 'order_details_page.dart';
import 'worker_active_order_details_page.dart';

class WorkerOrdersPage extends StatefulWidget {
  const WorkerOrdersPage({super.key});

  @override
  State<WorkerOrdersPage> createState() => _WorkerOrdersPageState();
}

class _WorkerOrdersPageState extends State<WorkerOrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // تحميل البيانات عند بدء الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
      final authState = context.read<AuthCubit>().state;
      if (authState.user != null) {
        context
            .read<WorkerCubit>()
            .startOrdersRealtimeForWorker(authState.user!.id);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // طريقة مساعدة لتحويل AuthUser إلى UserModel
  UserModel _convertAuthUserToUserModel(AuthUser authUser) {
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

  // تحميل الطلبات
  void _loadOrders() {
    if (!mounted) return;

    final authCubit = context.read<AuthCubit>();
    final authState = authCubit.state;

    if (authState.user != null) {
      final userModel = _convertAuthUserToUserModel(authState.user!);
      context.read<WorkerCubit>().getActiveOrders(userModel.id);
    }
  }

  // إضافة عنوان الصفحة بتصميم جذاب
  Widget _buildPageHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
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
              Icons.work_outline_rounded,
              color: AppTheme.primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'طلباتي',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'إدارة طلبات العملاء',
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState.user == null) {
          return const Center(
            child: Text('لم يتم العثور على بيانات المستخدم'),
          );
        }

        // تحويل AuthUser إلى UserModel
        final userModel = _convertAuthUserToUserModel(authState.user!);

        return BlocProvider<WorkerCubit>(
          create: (context) {
            final cubit = di.sl<WorkerCubit>();
            cubit.getActiveOrders(userModel.id);
            cubit.getNearbyRequests(userModel.id);
            return cubit;
          },
          child: BlocConsumer<WorkerCubit, WorkerState>(
            listener: (context, state) {
              if (state.status == WorkerStateStatus.orderError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        state.errorMessage ?? 'حدث خطأ أثناء تحميل البيانات'),
                    backgroundColor: AppTheme.errorColor,
                    duration: const Duration(seconds: 3),
                    action: SnackBarAction(
                      label: 'حاول مرة أخرى',
                      textColor: AppTheme.cardColor,
                      onPressed: _loadOrders,
                    ),
                  ),
                );
              }
            },
            builder: (context, state) {
              return Scaffold(
                backgroundColor: Colors.white,
                body: Column(
                  children: [
                    // إضافة مساحة افتراضية صغيرة جداً للأمان
                    SizedBox(height: MediaQuery.of(context).padding.top),
                    // عنوان الصفحة مع أنيميشن
                    FadeSlideAnimation(
                      child: _buildPageHeader(),
                      index: 0,
                      isVertical: true,
                    ),
                    // شريط التاب بتصميج محسن
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: CustomTabBar(
                        controller: _tabController,
                        tabs: const ['الجديدة', 'الجارية', 'المكتملة'],
                        onTabChange: (index) {
                          setState(() {});
                        },
                      ),
                    ),
                    // محتوى الطلبات
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildAvailableOrdersList(state),
                          _buildActiveOrdersList(state),
                          _buildOrdersList(status: 'completed'),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // دالة بناء قائمة الطلبات المتاحة (المعلقة)
  Widget _buildAvailableOrdersList(WorkerState state) {
    // استخدام الطلبات القريبة من WorkerCubit
    if (state.loadingRequests) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
        ),
      );
    }

    final availableRequests = state.nearbyRequests;

    if (availableRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_outlined,
              size: 80,
              color: AppTheme.textMedium.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد طلبات متاحة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ستظهر الطلبات المتاحة للقبول هنا',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textMedium.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final authCubit = context.read<AuthCubit>();
        if (authCubit.state.user != null) {
          final userModel = _convertAuthUserToUserModel(authCubit.state.user!);
          context.read<WorkerCubit>().getNearbyRequests(userModel.id);
        }
      },
      color: AppTheme.primaryColor,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.all(16),
        itemCount: availableRequests.length,
        itemBuilder: (context, index) {
          final request = availableRequests[index];
          return FadeSlideAnimation(
            child: _buildAvailableRequestCard(context, request),
            index: index,
            isVertical: true,
          );
        },
      ),
    );
  }

  // دالة بناء قائمة الطلبات النشطة
  Widget _buildActiveOrdersList(WorkerState state) {
    // فلترة الطلبات النشطة
    final activeOrders = state.activeOrders
        .where((order) =>
            order.status == 'accepted' ||
            order.status == 'on_the_way' ||
            order.status == 'arrived' ||
            order.status == 'in_progress')
        .toList();

    if (state.loadingOrders) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
        ),
      );
    }

    if (activeOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.work_off_outlined,
              size: 80,
              color: AppTheme.textMedium.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد طلبات نشطة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ستظهر الطلبات النشطة هنا',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textMedium.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final userModel =
            _convertAuthUserToUserModel(context.read<AuthCubit>().state.user!);
        context.read<WorkerCubit>().getActiveOrders(userModel.id);
      },
      color: AppTheme.primaryColor,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.all(16),
        itemCount: activeOrders.length,
        itemBuilder: (context, index) {
          return FadeSlideAnimation(
            child: _buildActiveOrderCard(context, activeOrders[index]),
            index: index,
            isVertical: true,
          );
        },
      ),
    );
  }

  // دالة بناء قائمة الطلبات بحالة معينة
  Widget _buildOrdersList({required String status}) {
    return BlocBuilder<WorkerCubit, WorkerState>(
      builder: (context, state) {
        if (state.loadingOrders) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
          );
        }

        // فلترة الطلبات حسب الحالة
        final filteredOrders = state.activeOrders
            .where((order) => order.status == status)
            .toList();

        if (filteredOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  status == 'accepted'
                      ? Icons.new_releases_outlined
                      : status == 'completed'
                          ? Icons.check_circle_outline
                          : Icons.receipt_long_outlined,
                  size: 80,
                  color: AppTheme.textMedium.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'لا توجد طلبات ${_getStatusText(status)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMedium,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'ستظهر الطلبات ${_getStatusText(status)} هنا',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMedium.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          );
        }

        return CustomRefreshIndicator(
          onRefresh: () async {
            _loadOrders();
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredOrders.length,
            itemBuilder: (context, index) {
              return FadeSlideAnimation(
                child: _buildActiveOrderCard(context, filteredOrders[index]),
                index: index,
                isVertical: true,
              );
            },
          ),
        );
      },
    );
  }

  // رسالة فارغة حسب حالة الطلب
  // removed: unused _getEmptyMessage

  // بناء بطاقة الطلب النشط
  Widget _buildActiveOrderCard(
      BuildContext context, WorkerActiveOrderModel order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رأس البطاقة
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _getStatusColor(order.status).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                      child: Text(
                        order.clientName[0],
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.clientName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          order.timeAgo,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(order.status),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // تفاصيل الطلب
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.handyman,
                        size: 16, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      order.service,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 16, color: AppTheme.errorColor),
                    const SizedBox(width: 8),
                    Expanded(child: Text(order.address)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.access_time,
                            size: 16, color: AppTheme.textMedium),
                        const SizedBox(width: 8),
                        Text(
                          order.formattedTotalTime,
                          style: TextStyle(
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${order.price} ج.م',
                        style: TextStyle(
                          color: AppTheme.successColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // أزرار العمليات حسب حالة الطلب
                _buildActionButtons(context, order),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // بناء أزرار العمليات حسب حالة الطلب
  Widget _buildActionButtons(
      BuildContext context, WorkerActiveOrderModel order) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed:
                order.clientPhone != null && order.clientPhone!.isNotEmpty
                    ? () {
                        _showCallClientDialog(context, order);
                      }
                    : null,
            icon: const Icon(Icons.phone),
            label: const Text('اتصال'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryColor,
              side: BorderSide(color: AppTheme.primaryColor),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context)
                  .push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<WorkerCubit>(),
                    child: WorkerActiveOrderDetailsPage(orderId: order.id),
                  ),
                ),
              )
                  .then((_) {
                // تحديث البيانات بعد العودة من صفحة التفاصيل
                final userModel = _convertAuthUserToUserModel(
                    context.read<AuthCubit>().state.user!);
                context.read<WorkerCubit>().getActiveOrders(userModel.id);
              });
            },
            icon: const Icon(Icons.visibility),
            label: const Text('التفاصيل'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  // دالة بناء كارت الطلب المتاح
  // دالة بناء كارد الطلب المتاح (من WorkerRequestModel)
  Widget _buildAvailableRequestCard(
      BuildContext context, WorkerRequestModel request) {
    final bool isUrgent = request.distance <= 2.0;
    final bool isHighPriority = request.price >= 200;

    Color cardBorderColor = AppTheme.primaryColor.withOpacity(0.3);
    List<Color> gradientColors = [Colors.white, Colors.grey.shade50];
    String priorityLabel = '';
    IconData priorityIcon = Icons.star;

    if (isUrgent) {
      cardBorderColor = AppTheme.successColor;
      gradientColors = [AppTheme.successColor.withOpacity(0.08), Colors.white];
      priorityLabel = 'قريب منك';
      priorityIcon = Icons.location_on;
    } else if (isHighPriority) {
      cardBorderColor = AppTheme.warningColor;
      gradientColors = [AppTheme.warningColor.withOpacity(0.08), Colors.white];
      priorityLabel = 'سعر مميز';
      priorityIcon = Icons.diamond;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        border: Border.all(color: cardBorderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: cardBorderColor.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            blurRadius: 8,
            offset: const Offset(-2, -2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رأس الكارد مع الأولوية
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primaryColor.withOpacity(0.8),
                        AppTheme.primaryColor,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.transparent,
                    child: Text(
                      request.clientName[0],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.clientName,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: AppTheme.textMedium,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            request.timeAgo,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textMedium,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (priorityLabel.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          cardBorderColor,
                          cardBorderColor.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: cardBorderColor.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          priorityIcon,
                          size: 12,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          priorityLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 20),

            // معلومات الخدمة والسعر
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.08),
                    AppTheme.primaryColor.withOpacity(0.03),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.handyman,
                      size: 22,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      request.service,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.successColor,
                          AppTheme.successColor.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.successColor.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.monetization_on,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${request.price} ج.م',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // الموقع والمسافة
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.location_on,
                      size: 18,
                      color: AppTheme.errorColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      request.address,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isUrgent
                            ? [
                                AppTheme.successColor,
                                AppTheme.successColor.withOpacity(0.8)
                              ]
                            : [
                                AppTheme.primaryColor,
                                AppTheme.primaryColor.withOpacity(0.8)
                              ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: (isUrgent
                                  ? AppTheme.successColor
                                  : AppTheme.primaryColor)
                              .withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.near_me,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${request.distance} كم',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (request.description.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.indigo.shade50,
                      Colors.indigo.shade50,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.blue.shade100,
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.description,
                        size: 16,
                        color: Colors.blue.shade600,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        request.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textMedium,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // أزرار العمل
            Column(
              children: [
                // زر التفاصيل
                Container(
                  width: double.infinity,
                  height: 48,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.shade400,
                        Colors.blue.shade600,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                OrderDetailsPage(request: request),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline,
                              color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'عرض التفاصيل',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // الأزرار الأخرى
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.red.shade400,
                              Colors.red.shade600,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _showRejectDialog(context, request),
                            borderRadius: BorderRadius.circular(14),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.close,
                                    color: Colors.white, size: 18),
                                SizedBox(width: 6),
                                Text(
                                  'رفض',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.orange.shade400,
                              Colors.orange.shade600,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () =>
                                _showNegotiationDialog(context, request),
                            borderRadius: BorderRadius.circular(14),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.chat_bubble_outline,
                                    color: Colors.white, size: 18),
                                SizedBox(width: 6),
                                Text(
                                  'مفاوضة',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.successColor,
                              AppTheme.successColor.withOpacity(0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.successColor.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () async {
                              final userModel = _convertAuthUserToUserModel(
                                  context.read<AuthCubit>().state.user!);
                              await context
                                  .read<WorkerCubit>()
                                  .acceptRequest(userModel.id, request.id);
                              if (!context.mounted) return;
                              // الانتقال مباشرة لتفاصيل الطلب النشط بنفس الCubit
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<WorkerCubit>(),
                                    child: WorkerActiveOrderDetailsPage(
                                        orderId: request.id),
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle,
                                    color: Colors.white, size: 18),
                                SizedBox(width: 6),
                                Text(
                                  'قبول',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // removed: unused _buildAvailableOrderCard

  // حوار الاتصال بالعميل
  void _showCallClientDialog(
      BuildContext context, WorkerActiveOrderModel order) {
    if (order.clientPhone == null || order.clientPhone!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('رقم الهاتف غير متوفر'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الاتصال بالعميل'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('هل تريد الاتصال بـ ${order.clientName}؟'),
            const SizedBox(height: 8),
            Text(
              order.clientPhone!,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);

              // تنفيذ وظيفة الاتصال باستخدام url_launcher
              final phoneNumber = order.clientPhone;
              final phoneUri = Uri.parse('tel:$phoneNumber');

              try {
                if (await canLaunchUrl(phoneUri)) {
                  await launchUrl(phoneUri);
                } else {
                  // إذا لم نتمكن من فتح تطبيق الاتصال
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('لا يمكن فتح تطبيق الاتصال'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('حدث خطأ: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.phone),
            label: const Text('اتصال'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
            ),
          ),
        ],
      ),
    );
  }

  // لون حالة الطلب
  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return AppTheme.primaryColor;
      case 'on_the_way':
        return Colors.indigo;
      case 'arrived':
        return Colors.teal;
      case 'in_progress':
        return AppTheme.warningColor;
      case 'completed':
        return AppTheme.successColor;
      case 'cancelled':
        return AppTheme.errorColor;
      default:
        return AppTheme.textMedium;
    }
  }

  // نص حالة الطلب
  String _getStatusText(String status) {
    switch (status) {
      case 'accepted':
        return 'تم قبول الطلب';
      case 'on_the_way':
        return 'في الطريق';
      case 'arrived':
        return 'وصل للموقع';
      case 'in_progress':
        return 'قيد التنفيذ';
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      default:
        return 'غير معروف';
    }
  }

  // حوار رفض الطلب
  void _showRejectDialog(BuildContext context, WorkerRequestModel request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: AppTheme.errorColor,
            ),
            const SizedBox(width: 8),
            const Text('رفض الطلب'),
          ],
        ),
        content: const Text(
          'هل أنت متأكد من رفض هذا الطلب؟\nلن تتمكن من التراجع عن هذا القرار.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          UnifiedButton(
            text: 'رفض الطلب',
            type: ButtonType.danger,
            size: ButtonSize.small,
            onPressed: () {
              Navigator.pop(context);
              final userModel = _convertAuthUserToUserModel(
                  context.read<AuthCubit>().state.user!);
              context
                  .read<WorkerCubit>()
                  .rejectRequest(userModel.id, request.id);
            },
          ),
        ],
      ),
    );
  }

  // حوار مفاوضة السعر
  void _showNegotiationDialog(
      BuildContext context, WorkerRequestModel request) {
    final TextEditingController priceController = TextEditingController();
    final TextEditingController messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.chat_bubble_outline,
              color: AppTheme.warningColor,
            ),
            const SizedBox(width: 8),
            const Text('مفاوضة السعر'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'السعر الحالي: \${request.price} ج.م',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textLight,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'السعر المقترح (ج.م)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'رسالة للعميل (اختياري)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.message),
                hintText: 'اكتب رسالة توضح سبب تغيير السعر...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          UnifiedButton(
            text: 'إرسال العرض',
            type: ButtonType.secondary,
            size: ButtonSize.small,
            onPressed: () {
              if (priceController.text.isNotEmpty) {
                Navigator.pop(context);
                // TODO: إضافة منطق إرسال عرض المفاوضة
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'تم إرسال عرض المفاوضة بسعر \${priceController.text} ج.م',
                    ),
                    backgroundColor: AppTheme.accentColor,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
