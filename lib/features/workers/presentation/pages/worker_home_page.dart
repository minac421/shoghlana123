import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'worker_earnings_dashboard_page.dart';
import 'worker_boosts_page.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_card.dart';
import '../../../../core/animations/fade_slide_animation.dart';
import '../../../../core/models/worker_boost_model.dart';
import '../../../../core/services/worker_boost_service.dart';
import '../../../../core/services/smart_ad_service.dart';
import '../../../../core/widgets/worker_boost_card.dart';
import '../../../../core/widgets/native_ad_widget.dart';
import '../../../../injection_container.dart' as di;
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../domain/models/worker_request_model.dart';
import '../../domain/models/worker_active_order_model.dart';
import '../cubit/worker_cubit.dart';
import '../cubit/worker_state.dart';
import '../widgets/availability_status_widget.dart';
import 'order_details_page.dart';

class WorkerHomePage extends StatefulWidget {
  const WorkerHomePage({super.key});

  @override
  State<WorkerHomePage> createState() => _WorkerHomePageState();
}

class _WorkerHomePageState extends State<WorkerHomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _pageVisible = false;
  bool _showSmartAds = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // جدولة إظهار الصفحة بعد بناء الواجهة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => _pageVisible = true);
    });

    // إظهار إعلانات ذكية بعد 30 ثانية
    _scheduleSmartAds();
  }

  void _scheduleSmartAds() {
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted && SmartAdService.instance.shouldShowAd()) {
        setState(() {
          _showSmartAds = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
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

  // تحميل الطلبات القريبة
  void _loadNearbyRequests() {
    if (!mounted) return; // تأكد من أن الـ widget لا يزال موجودًا

    final authCubit = context.read<AuthCubit>();
    final authState = authCubit.state;

    if (authState.user != null) {
      final userModel = _convertAuthUserToUserModel(authState.user!);
      context.read<WorkerCubit>().getNearbyRequests(userModel.id);
    }
  }

  // تحميل الطلبات النشطة
  void _loadActiveOrders() {
    if (!mounted) return; // تأكد من أن الـ widget لا يزال موجودًا

    final authCubit = context.read<AuthCubit>();
    final authState = authCubit.state;

    if (authState.user != null) {
      final userModel = _convertAuthUserToUserModel(authState.user!);
      context.read<WorkerCubit>().getActiveOrders(userModel.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState.user == null) {
          return const Center(child: Text('لم يتم العثور على بيانات المستخدم'));
        }
        final userModel = _convertAuthUserToUserModel(authState.user!);
        return BlocProvider<WorkerCubit>(
          create: (context) {
            final cubit = di.sl<WorkerCubit>();
            cubit.getWorkerStatus(userModel.id);
            // تحميل الطلبات القريبة والنشطة فور إنشاء الـ cubit
            Future.microtask(() {
              cubit.getNearbyRequests(userModel.id);
              cubit.getActiveOrders(userModel.id);
            });
            return cubit;
          },
          child: Scaffold(
            backgroundColor: AppTheme.backgroundColor,
            appBar: UnifiedAppBar(
              title: 'شغلانة',
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            WorkerBoostsPage(workerId: userModel.id),
                      ),
                    );
                  },
                  icon: const Icon(Icons.rocket_launch),
                  tooltip: 'التعزيزات',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_outlined),
                ),
              ],
            ),
            body: AnimatedOpacity(
              opacity: _pageVisible ? 1 : 0,
              duration: const Duration(milliseconds: 600),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // معلومات العامل مع حالة الجاهزية
                    FadeSlideAnimation(
                      child: _buildWorkerHeaderWithStatus(
                          userModel, context.watch<WorkerCubit>().state),
                      index: 0,
                    ),

                    // الطلبات الجديدة - الأولوية الأولى
                    FadeSlideAnimation(
                      child: _buildNewRequestsSection(),
                      index: 1,
                    ),

                    // إحصائيات سريعة مدمجة
                    FadeSlideAnimation(
                      child: _buildQuickStats(
                          userModel, context.watch<WorkerCubit>().state),
                      index: 2,
                    ),

                    // الطلبات الحالية
                    FadeSlideAnimation(
                      child: _buildCurrentJobsSection(),
                      index: 3,
                    ),

                    // أزرار العمل السريعة
                    FadeSlideAnimation(
                      child: _buildQuickActionButtons(context, userModel),
                      index: 4,
                    ),

                    // نصيحة يومية مبسطة
                    if (_showSmartAds)
                      FadeSlideAnimation(
                        child: _buildDailyTipCard(),
                        index: 5,
                      ),

                    // آراء العملاء
                    FadeSlideAnimation(
                      child: _buildReviewsSection(),
                      index: 6,
                    ),

                    // قسم التعزيزات (في النهاية)
                    FadeSlideAnimation(
                      child: _buildActiveBoostsSection(userModel),
                      index: 7,
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // بطاقة رزق اليوم - مدمجة ومحسنة
  Widget _buildDailyEarningsCard(UserModel user, WorkerState state) {
    final todayEarnings = state.workerStatus?.totalEarningsToday ?? 0;
    return UnifiedCard(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WorkerEarningsDashboardPage(
                workerId: user.id,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.successColor.withOpacity(0.1),
                AppTheme.successColor.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.monetization_on,
                  color: AppTheme.successColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رزق اليوم',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.successColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$todayEarnings ج.م',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.successColor,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // زر جاهز للشغل
  Widget _buildReadyForWorkButton(UserModel user, WorkerState state) {
    final isAvailable = state.workerStatus?.isAvailable ?? false;
    final isLoading = state.status == WorkerStateStatus.loading;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: UnifiedButton(
        text: isAvailable ? 'جاهز تستقبل شغل' : 'اضغط لو جاهز للشغل',
        icon: isAvailable ? Icons.check_circle : Icons.work,
        onPressed: isLoading
            ? null
            : () {
                context
                    .read<WorkerCubit>()
                    .updateAvailabilityStatus(user.id, !isAvailable);
              },
        type: isAvailable ? ButtonType.success : ButtonType.primary,
        size: ButtonSize.large,
        isLoading: isLoading,
      ),
    );
  }

  // نصيحة يومية
  Widget _buildDailyTipCard() {
    return UnifiedCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
      child: Row(
        children: [
          Icon(Icons.lightbulb, color: AppTheme.primaryColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'ابتسم للعميل، رزقك على الله. لو عندك مشكلة في الطلب تواصل مع الدعم فوراً!',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // زر الخريطة
  Widget _buildMapButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: UnifiedButton(
        text: 'شوف أقرب شغل على الخريطة',
        icon: Icons.map,
        onPressed: () {
          Navigator.pushNamed(context, '/worker-location-demo');
        },
        type: ButtonType.primary,
        size: ButtonSize.large,
      ),
    );
  }

  // معلومات العامل مع حالة الجاهزية - مدمجة
  Widget _buildWorkerHeaderWithStatus(UserModel user, WorkerState state) {
    final isAvailable = state.workerStatus?.isAvailable ?? false;
    final isLoading = state.status == WorkerStateStatus.loading;

    return UnifiedCard(
      margin: const EdgeInsets.all(20),
      child: Column(
        children: [
          // معلومات العامل
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: isAvailable
                          ? AppTheme.successColor
                          : AppTheme.primaryColor,
                      width: 3),
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: (isAvailable
                          ? AppTheme.successColor
                          : AppTheme.primaryColor)
                      .withOpacity(0.1),
                  child: Icon(Icons.person,
                      size: 40,
                      color: isAvailable
                          ? AppTheme.successColor
                          : AppTheme.primaryColor),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'كهربائي',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.textMedium,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.warningColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, size: 14, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                '4.8',
                                style: TextStyle(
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
                  ],
                ),
              ),
              // حالة الجاهزية
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color:
                      isAvailable ? AppTheme.successColor : AppTheme.errorColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isAvailable ? Icons.check_circle : Icons.pause_circle,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isAvailable ? 'متاح' : 'غير متاح',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // زر تغيير حالة الجاهزية
          UnifiedButton(
            text:
                isAvailable ? 'إيقاف استقبال الطلبات' : 'جاهز لاستقبال الطلبات',
            icon: isAvailable ? Icons.pause : Icons.play_arrow,
            onPressed: isLoading
                ? null
                : () {
                    context
                        .read<WorkerCubit>()
                        .updateAvailabilityStatus(user.id, !isAvailable);
                  },
            type: isAvailable ? ButtonType.outlined : ButtonType.success,
            size: ButtonSize.large,
            fullWidth: true,
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }

  // إحصائيات سريعة مدمجة
  Widget _buildQuickStats(UserModel user, WorkerState state) {
    final workerStatus = state.workerStatus;
    final todayEarnings = workerStatus?.totalEarningsToday ?? 0;
    final monthEarnings = workerStatus?.totalEarningsMonth ?? 0;
    final completedOrders = workerStatus?.completedOrdersCount ?? 0;
    final rating = workerStatus?.rating ?? 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // رزق اليوم
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        WorkerEarningsDashboardPage(workerId: user.id),
                  ),
                );
              },
              child: UnifiedCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(Icons.monetization_on,
                          color: AppTheme.successColor, size: 28),
                      const SizedBox(height: 8),
                      Text(
                        '$todayEarnings ج.م',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'اليوم',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textMedium,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // الطلبات المكتملة
          Expanded(
            child: UnifiedCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(Icons.check_circle,
                        color: AppTheme.primaryColor, size: 28),
                    const SizedBox(height: 8),
                    Text(
                      '$completedOrders',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'مكتمل',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMedium,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // التقييم
          Expanded(
            child: UnifiedCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(Icons.star, color: AppTheme.warningColor, size: 28),
                    const SizedBox(height: 8),
                    Text(
                      '$rating',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تقييم',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMedium,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // أزرار العمل السريعة
  Widget _buildQuickActionButtons(BuildContext context, UserModel user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: UnifiedButton(
              text: 'الخريطة',
              icon: Icons.map,
              onPressed: () {
                Navigator.pushNamed(context, '/worker-location-demo');
              },
              type: ButtonType.primary,
              size: ButtonSize.large,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: UnifiedButton(
              text: 'التعزيزات',
              icon: Icons.rocket_launch,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WorkerBoostsPage(workerId: user.id),
                  ),
                );
              },
              type: ButtonType.outlined,
              size: ButtonSize.large,
            ),
          ),
        ],
      ),
    );
  }

  // Widget الجديد للجسم (احتفظ بالقديم للمرجع)
  Widget _buildWorkerHeader(UserModel user) {
    return UnifiedCard(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryColor, width: 3),
            ),
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
              child: Icon(Icons.person, size: 44, color: AppTheme.primaryColor),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'كهربائي',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.textMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star,
                              size: 14, color: AppTheme.warningColor),
                          const SizedBox(width: 4),
                          Text(
                            '4.8',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.cardColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // الانتقال إلى صفحة الملف الشخصي
            },
            icon: Icon(
              Icons.edit,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  // قسم الإحصائيات المحسن
  Widget _buildStatistics(WorkerState state) {
    final workerStatus = state.workerStatus;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.05),
            AppTheme.backgroundColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.analytics,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'إحصائياتك',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // الصف الأول - الأرباح
          Row(
            children: [
              _buildStatCard(
                'رزق اليوم',
                '${workerStatus?.totalEarningsToday ?? 0} ج.م',
                Icons.today,
                AppTheme.successColor,
                isEarnings: true,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                'الشهر الحالي',
                '${workerStatus?.totalEarningsMonth ?? 0} ج.م',
                Icons.calendar_month,
                AppTheme.primaryColor,
                isEarnings: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // الصف الثاني - الأداء
          Row(
            children: [
              _buildStatCard(
                'طلبات مكتملة',
                '${workerStatus?.completedOrdersCount ?? 0}',
                Icons.task_alt,
                AppTheme.informationColor,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                'تقييمك',
                '${workerStatus?.rating ?? 0.0}⭐',
                Icons.star_rate,
                AppTheme.warningColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // بطاقة إحصائية محسنة
  Widget _buildStatCard(String title, String value, IconData icon, Color color,
      {bool isEarnings = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMedium,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: isEarnings ? 15 : 16,
                fontWeight: FontWeight.bold,
                color: isEarnings ? AppTheme.successColor : AppTheme.textDark,
              ),
            ),
            if (isEarnings) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'نشط',
                  style: TextStyle(
                    fontSize: 9,
                    color: AppTheme.successColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // قسم الطلبات الجديدة - محسن ومنظم
  Widget _buildNewRequestsSection() {
    return BlocBuilder<WorkerCubit, WorkerState>(
      builder: (context, state) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عنوان القسم مع الأزرار
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor.withOpacity(0.08),
                      AppTheme.backgroundColor,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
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
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.notifications_active,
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
                            'طلبات جديدة قريبة منك',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${state.nearbyRequests.length} طلب متاح',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.textMedium,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        if (state.loadingRequests)
                          Container(
                            margin: const EdgeInsets.only(left: 12),
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.primaryColor),
                            ),
                          ),
                        IconButton(
                          onPressed: () {
                            final userModel = _convertAuthUserToUserModel(
                                context.read<AuthCubit>().state.user!);
                            context
                                .read<WorkerCubit>()
                                .getNearbyRequests(userModel.id);
                          },
                          icon: Icon(Icons.refresh,
                              color: AppTheme.primaryColor, size: 24),
                          tooltip: 'تحديث',
                          padding: const EdgeInsets.all(12),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/worker/requests');
                          },
                          icon: Icon(Icons.arrow_forward_ios,
                              color: AppTheme.primaryColor, size: 20),
                          tooltip: 'عرض الكل',
                          padding: const EdgeInsets.all(12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // قائمة الطلبات
              if (state.nearbyRequests.isEmpty && !state.loadingRequests)
                _buildEmptyRequestsMessage()
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.nearbyRequests.length,
                  itemBuilder: (context, index) {
                    final request = state.nearbyRequests[index];
                    return FadeSlideAnimation(
                      child: _buildRequestCard(context, request),
                      index: index,
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  // رسالة عندما لا توجد طلبات جديدة - محسنة
  Widget _buildEmptyRequestsMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.informationColor.withOpacity(0.05),
            AppTheme.backgroundColor,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.informationColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.informationColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off,
              color: AppTheme.informationColor,
              size: 32,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'لا توجد طلبات جديدة حالياً',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'سيتم إشعارك فوراً عند وصول طلبات جديدة في منطقتك',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textMedium,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    final userModel = _convertAuthUserToUserModel(
                        context.read<AuthCubit>().state.user!);
                    context.read<WorkerCubit>().getNearbyRequests(userModel.id);
                  },
                  icon: Icon(Icons.refresh, size: 18),
                  label: Text('تحديث الآن'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: AppTheme.cardColor,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, '/worker/map');
                  },
                  icon: Icon(Icons.map, size: 18),
                  label: Text('عرض الخريطة'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    side: BorderSide(color: AppTheme.primaryColor),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // بطاقة طلب جديد - محسنة مع أولوية بصرية
  Widget _buildRequestCard(BuildContext context, WorkerRequestModel request) {
    final userModel =
        _convertAuthUserToUserModel(context.read<AuthCubit>().state.user!);

    // تحديد نوع الأولوية بناءً على المسافة والوقت
    final isUrgent = request.distance <= 2.0; // طلب قريب
    final isHighPriority = request.price >= 100; // طلب بسعر عالي

    Color cardBorderColor = AppTheme.primaryColor.withOpacity(0.3);
    Color cardBackgroundColor = AppTheme.cardColor;
    String priorityLabel = '';

    if (isUrgent) {
      cardBorderColor = AppTheme.successColor;
      cardBackgroundColor = AppTheme.successColor.withOpacity(0.05);
      priorityLabel = 'قريب منك';
    } else if (isHighPriority) {
      cardBorderColor = AppTheme.warningColor;
      cardBackgroundColor = AppTheme.warningColor.withOpacity(0.05);
      priorityLabel = 'سعر مميز';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor, width: 2),
        color: cardBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: cardBorderColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رأس الكارد مع الأولوية
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                  child: Text(
                    request.clientName[0],
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.clientName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      Text(
                        request.timeAgo,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                if (priorityLabel.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: cardBorderColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      priorityLabel,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // معلومات الخدمة والسعر
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.handyman, size: 20, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      request.service,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${request.price} ج.م',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // الموقع والمسافة
            Row(
              children: [
                Icon(Icons.location_on, size: 18, color: AppTheme.errorColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    request.address,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isUrgent
                        ? AppTheme.successColor.withOpacity(0.2)
                        : AppTheme.primaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${request.distance} كم',
                    style: TextStyle(
                      fontSize: 12,
                      color: isUrgent
                          ? AppTheme.successColor
                          : AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            if (request.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  request.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMedium,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // أزرار العمل المحسنة
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: UnifiedButton(
                    text: 'التفاصيل',
                    icon: Icons.info_outline,
                    type: ButtonType.outlined,
                    size: ButtonSize.large,
                    onPressed: () {
                      print(
                          '🖱️ [UI] تم النقر على زر التفاصيل للطلب: ${request.id}');
                      print(
                          '📋 [UI] بيانات الطلب الحالية: ${request.clientName} - ${request.service}');

                      // الانتقال إلى صفحة تفاصيل الطلب
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrderDetailsPage(request: request),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: UnifiedButton(
                    text: 'قبول',
                    icon: Icons.check_circle,
                    type: ButtonType.success,
                    size: ButtonSize.large,
                    onPressed: () {
                      _showAcceptConfirmDialog(context, userModel.id, request);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // عرض تفاصيل الطلب مباشرة من البيانات المحملة
  void _showRequestDetailsDialogDirect(BuildContext context, WorkerRequestModel request) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withOpacity(0.05),
                AppTheme.backgroundColor,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // رأس الدايلوج
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.info_outline,
                        color: AppTheme.primaryColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تفاصيل الطلب',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          Text(
                            'مراجعة تفاصيل الطلب',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close,
                        color: AppTheme.textLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // معلومات العميل
                _buildDetailSection(
                  'معلومات العميل',
                  Icons.person,
                  [
                    _buildDetailRow(
                        'الاسم', request.clientName, Icons.account_circle),
                    _buildDetailRow('الهاتف',
                        request.clientPhone ?? 'غير متوفر', Icons.phone),
                  ],
                ),
                const SizedBox(height: 16),

                // تفاصيل الخدمة
                _buildDetailSection(
                  'تفاصيل الخدمة',
                  Icons.build,
                  [
                    _buildDetailRow(
                        'نوع الخدمة', request.service, Icons.construction),
                    _buildLocationRow(request),
                    if (request.description.isNotEmpty)
                      _buildDetailRow(
                          'الوصف', request.description, Icons.description),
                    _buildDetailRow(
                        'المسافة',
                        '${request.distance.toStringAsFixed(1)} كم',
                        Icons.directions),
                  ],
                ),
                const SizedBox(height: 16),

                // السعر والمفاوضة
                _buildPriceSection(request),
                const SizedBox(height: 24),

                // أزرار العمل
                Row(
                  children: [
                    Expanded(
                      child: UnifiedButton(
                        text: 'رفض',
                        icon: Icons.close,
                        type: ButtonType.danger,
                        size: ButtonSize.large,
                        onPressed: () {
                          Navigator.pop(context);
                          _showRejectDialog(context, request);
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: UnifiedButton(
                        text: 'مفاوضة',
                        icon: Icons.chat_bubble_outline,
                        type: ButtonType.secondary,
                        size: ButtonSize.large,
                        onPressed: () {
                          Navigator.pop(context);
                          _showNegotiationDialog(context, request);
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: UnifiedButton(
                        text: 'قبول',
                        icon: Icons.check_circle,
                        type: ButtonType.success,
                        size: ButtonSize.large,
                        onPressed: () {
                          Navigator.pop(context);
                          final userModel = _convertAuthUserToUserModel(
                              context.read<AuthCubit>().state.user!);
                          context
                              .read<WorkerCubit>()
                              .acceptRequest(userModel.id, request.id);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // باقي الـ methods (Dialogs) - مبسطة
  void _showRequestDetailsDialog(BuildContext context, String requestId) {
    showDialog(
      context: context,
      builder: (context) => BlocBuilder<WorkerCubit, WorkerState>(
        builder: (context, state) {
          if (state.status == WorkerStateStatus.requestLoading) {
            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'جاري تحميل تفاصيل الطلب',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // معالجة حالة الخطأ
          if (state.status == WorkerStateStatus.requestError) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.error, color: AppTheme.errorColor),
                  const SizedBox(width: 8),
                  const Text('خطأ'),
                ],
              ),
              content: Text(
                state.errorMessage ?? 'فشل في تحميل تفاصيل الطلب',
                style: TextStyle(color: AppTheme.textDark),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إغلاق'),
                ),
                UnifiedButton(
                  text: 'إعادة المحاولة',
                  type: ButtonType.primary,
                  size: ButtonSize.small,
                  onPressed: () {
                    Navigator.pop(context);
                    context.read<WorkerCubit>().getRequestDetails(requestId);
                    _showRequestDetailsDialog(context, requestId);
                  },
                ),
              ],
            );
          }

          final request = state.selectedRequest;
          if (request == null) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.warning, color: AppTheme.warningColor),
                  const SizedBox(width: 8),
                  const Text('تحذير'),
                ],
              ),
              content: const Text(
                'لم يتم العثور على تفاصيل الطلب. قد يكون الطلب غير متاح أو تم حذفه.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إغلاق'),
                ),
                UnifiedButton(
                  text: 'إعادة المحاولة',
                  type: ButtonType.primary,
                  size: ButtonSize.small,
                  onPressed: () {
                    Navigator.pop(context);
                    context.read<WorkerCubit>().getRequestDetails(requestId);
                    _showRequestDetailsDialog(context, requestId);
                  },
                ),
              ],
            );
          }

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.05),
                    AppTheme.backgroundColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // رأس النافذة
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.assignment_outlined,
                          color: AppTheme.primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تفاصيل الطلب',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            Text(
                              'رقم الطلب: ${request.id.substring(0, 8)}...',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // معلومات العميل
                  _buildDetailSection(
                    'معلومات العميل',
                    Icons.person,
                    [
                      _buildDetailRow(
                          'الاسم', request.clientName, Icons.account_circle),
                      _buildDetailRow('الهاتف',
                          request.clientPhone ?? 'غير متوفر', Icons.phone),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // تفاصيل الخدمة
                  _buildDetailSection(
                    'تفاصيل الخدمة',
                    Icons.build,
                    [
                      _buildDetailRow(
                          'نوع الخدمة', request.service, Icons.construction),
                      _buildDetailRow(
                          'الموقع', request.address, Icons.location_on),
                      if (request.description.isNotEmpty)
                        _buildDetailRow(
                            'الوصف', request.description, Icons.description),
                      _buildDetailRow(
                          'المسافة',
                          '${request.distance.toStringAsFixed(1)} كم',
                          Icons.directions),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // السعر والمفاوضة
                  _buildPriceSection(request),
                  const SizedBox(height: 24),

                  // أزرار العمل
                  Row(
                    children: [
                      Expanded(
                        child: UnifiedButton(
                          text: 'رفض',
                          icon: Icons.close,
                          type: ButtonType.danger,
                          size: ButtonSize.large,
                          onPressed: () {
                            Navigator.pop(context);
                            _showRejectDialog(context, request);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: UnifiedButton(
                          text: 'مفاوضة',
                          icon: Icons.chat_bubble_outline,
                          type: ButtonType.secondary,
                          size: ButtonSize.large,
                          onPressed: () {
                            Navigator.pop(context);
                            _showNegotiationDialog(context, request);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: UnifiedButton(
                          text: 'قبول',
                          icon: Icons.check_circle,
                          type: ButtonType.success,
                          size: ButtonSize.large,
                          onPressed: () {
                            Navigator.pop(context);
                            final userModel = _convertAuthUserToUserModel(
                                context.read<AuthCubit>().state.user!);
                            context
                                .read<WorkerCubit>()
                                .acceptRequest(userModel.id, request.id);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAcceptConfirmDialog(
      BuildContext context, String workerId, WorkerRequestModel request) {
    // حساب الوقت المتوقع للوصول (تقدير بناءً على المسافة)
    final estimatedTime =
        (request.distance * 10).round(); // 10 دقائق لكل كيلومتر
    final isUrgent = request.distance <= 2.0;
    final isHighPriority = request.price >= 100;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withOpacity(0.05),
                AppTheme.backgroundColor,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رأس الدايلوج
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: AppTheme.successColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تأكيد قبول الطلب',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        Text(
                          'مراجعة تفاصيل الطلب قبل القبول',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isUrgent || isHighPriority)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isUrgent
                            ? AppTheme.successColor
                            : AppTheme.warningColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isUrgent ? 'قريب' : 'مميز',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 20),

              // معلومات العميل والخدمة
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor:
                              AppTheme.primaryColor.withOpacity(0.2),
                          child: Text(
                            request.clientName[0],
                            style: TextStyle(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                request.clientName,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              Text(
                                request.service,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.successColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${request.price} ج.م',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // معلومات الموقع والوقت
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  color: AppTheme.errorColor,
                                  size: 20,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${request.distance} كم',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                                Text(
                                  'المسافة',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.textMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$estimatedTime د',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                                Text(
                                  'وقت الوصول',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.textMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // العنوان
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.place,
                      color: AppTheme.textMedium,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        request.address,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (request.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'وصف الطلب:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textMedium,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        request.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // أزرار العمل
              Row(
                children: [
                  Expanded(
                    child: UnifiedButton(
                      text: 'إلغاء',
                      icon: Icons.close,
                      type: ButtonType.outlined,
                      size: ButtonSize.large,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: UnifiedButton(
                      text: 'قبول الطلب',
                      icon: Icons.check_circle,
                      type: ButtonType.success,
                      size: ButtonSize.large,
                      onPressed: () {
                        Navigator.pop(context);
                        context
                            .read<WorkerCubit>()
                            .acceptRequest(workerId, request.id);

                        // إظهار رسالة تأكيد
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.white),
                                const SizedBox(width: 8),
                                Text('تم قبول الطلب بنجاح! سيتم إخطار العميل.'),
                              ],
                            ),
                            backgroundColor: AppTheme.successColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // قسم الوظائف الحالية - مبسط
  Widget _buildCurrentJobsSection() {
    return BlocBuilder<WorkerCubit, WorkerState>(
      builder: (context, state) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.work,
                      color: AppTheme.warningColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'الطلبات الحالية',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (state.activeOrders.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.informationColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.informationColor.withOpacity(0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.informationColor,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'لا توجد طلبات حالية',
                          style: TextStyle(
                            color: AppTheme.textMedium,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.activeOrders.length,
                  itemBuilder: (context, index) {
                    final order = state.activeOrders[index];
                    return UnifiedCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.warningColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.work,
                                color: AppTheme.warningColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'طلب نشط',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'جاري التنفيذ',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppTheme.textMedium,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            UnifiedButton(
                              text: 'عرض',
                              type: ButtonType.primary,
                              size: ButtonSize.medium,
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReviewsSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'آراء العملاء',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'عرض الكل',
                  style: TextStyle(color: AppTheme.primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FadeSlideAnimation(
            child: UnifiedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        child: Text(
                          'ر',
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ريم أحمد',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          Text(
                            'منذ أسبوع',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMedium,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            Icons.star,
                            color: AppTheme.warningColor,
                            size: 16,
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'ممتاز جدًا، أنجز العمل بسرعة وجودة عالية، وكان محترفًا في التعامل. أنصح به بشدة.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
            ),
            index: 0,
          ),
        ],
      ),
    );
  }

  // قسم التعزيزات النشطة
  Widget _buildActiveBoostsSection(UserModel user) {
    return FutureBuilder<List<WorkerBoostModel>>(
      future: WorkerBoostService.instance.getActiveBoosts(user.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: UnifiedCard(
              child: Center(
                child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                ),
              ),
            ),
          );
        }

        final activeBoosts = snapshot.data ?? [];

        return Container(
          margin: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // العنوان مع زر المزيد
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.rocket_launch,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'التعزيزات النشطة',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      if (activeBoosts.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${activeBoosts.length}',
                            style: TextStyle(
                              color: AppTheme.cardColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              WorkerBoostsPage(workerId: user.id),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.add_circle_outline,
                      size: 16,
                      color: AppTheme.primaryColor,
                    ),
                    label: Text(
                      'إضافة تعزيز',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // محتوى التعزيزات
              if (activeBoosts.isEmpty) ...[
                _buildNoActiveBoostsCard(user),
              ] else ...[
                // التعزيزات النشطة مع مدمج
                SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: activeBoosts.length,
                    itemBuilder: (context, index) {
                      final boost = activeBoosts[index];
                      return WorkerBoostCard(
                        boost: boost,
                        workerId: user.id,
                        isCompact: true,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // نصيحة للتعزيزات
                UnifiedCard(
                  backgroundColor: AppTheme.successColor.withOpacity(0.1),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.successColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'تعزيزاتك نشطة! ستحصل على المزيد من العملاء والطلبات.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.successColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // بطاقة عدم وجود تعزيزات نشطة
  Widget _buildNoActiveBoostsCard(UserModel user) {
    return UnifiedCard(
      backgroundColor: AppTheme.primaryColor.withOpacity(0.05),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.trending_up,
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
                      'عزز حسابك الآن!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'شاهد إعلانات واحصل على أولوية في الطلبات',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // مميزات التعزيز
          Row(
            children: [
              _buildBoostFeature('🔝', 'أولوية'),
              _buildBoostFeature('⭐', 'بروفايل مميز'),
              _buildBoostFeature('🚀', 'طلبات أكثر'),
              _buildBoostFeature('💎', 'ميزات مميزة'),
            ],
          ),

          const SizedBox(height: 16),

          // زر التعزيز
          UnifiedButton(
            text: 'ابدأ التعزيز الآن',
            icon: Icons.play_circle_filled,
            type: ButtonType.primary,
            size: ButtonSize.medium,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WorkerBoostsPage(workerId: user.id),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ميزة تعزيز صغيرة
  Widget _buildBoostFeature(String emoji, String text) {
    return Expanded(
      child: Column(
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              color: AppTheme.textMedium,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // إعلان نصيحة للصنايعي
  Widget _buildWorkerTipAd() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                Colors.green.withOpacity(0.1),
                AppTheme.cardColor,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'نصيحة مهمة',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      setState(() {
                        _showSmartAds = false;
                      });
                      SmartAdService.instance.recordAdDismissed();
                    },
                    icon: Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.lightbulb,
                      color: Colors.green,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'اكسب ثقة العملاء',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'كن سريع في الرد ومهذب في التعامل',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      SmartAdService.instance.recordAdClicked();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'شكراً',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // إعلان ترويج الخدمات
  Widget _buildServicePromotionAd() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withOpacity(0.1),
                AppTheme.cardColor,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'عرض خاص',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      setState(() {
                        _showSmartAds = false;
                      });
                      SmartAdService.instance.recordAdDismissed();
                    },
                    icon: Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.star,
                      color: AppTheme.primaryColor,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'عزز حسابك واحصل على طلبات أكثر',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'شاهد إعلانات واحصل على أولوية في الطلبات',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMedium,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    SmartAdService.instance.recordAdClicked();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkerBoostsPage(
                          workerId:
                              context.read<AuthCubit>().state.user?.id ?? '',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'ابدأ التعزيز الآن',
                    style: TextStyle(
                      color: AppTheme.cardColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(
      String title, IconData icon, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: AppTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppTheme.textLight,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppTheme.textLight,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textDark,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow(WorkerRequestModel request) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on,
                color: AppTheme.textLight,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'موقع العميل: ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textLight,
                ),
              ),
              Expanded(
                child: Text(
                  request.address,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          // إضافة خريطة صغيرة إذا كانت الإحداثيات متوفرة
          if (request.locationLat != null && request.locationLng != null) ...[
            const SizedBox(height: 8),
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.dividerColor),
                color: AppTheme.primaryColor.withOpacity(0.05),
              ),
              child: InkWell(
                onTap: () {
                  // يمكن إضافة فتح خريطة خارجية هنا
                  _openLocationInMap(request.locationLat!, request.locationLng!);
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.map,
                        size: 24,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'عرض الموقع على الخريطة',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textDark,
                              ),
                            ),
                            Text(
                              'المسافة: ${request.distance.toStringAsFixed(1)} كم',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: AppTheme.textLight,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openLocationInMap(double lat, double lng) async {
    // إنشاء رابط Google Maps
    final googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    
    // إنشاء رابط Apple Maps للـ iOS
    final appleMapsUrl = Uri.parse('https://maps.apple.com/?q=$lat,$lng');
    
    try {
      // محاولة فتح Google Maps أولاً
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(appleMapsUrl)) {
        // إذا لم يتمكن من فتح Google Maps، جرب Apple Maps
        await launchUrl(appleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        // إذا لم يتمكن من فتح أي منهما، اعرض رسالة خطأ
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لا يمكن فتح تطبيق الخرائط'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // في حالة حدوث خطأ
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في فتح الخريطة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildPriceSection(WorkerRequestModel request) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.attach_money,
                color: AppTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'السعر المطلوب',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${request.price}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'ج.م',
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'يمكنك مفاوضة العميل على السعر أو قبول السعر المطلوب',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textLight,
            ),
          ),
        ],
      ),
    );
  }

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
              'السعر الحالي: ${request.price} ج.م',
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
                      'تم إرسال عرض المفاوضة بسعر ${priceController.text} ج.م',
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
