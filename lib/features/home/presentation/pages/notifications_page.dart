import 'package:flutter/material.dart';
import 'package:shoglana/core/theme/app_theme.dart';
import '../../../../core/constants/colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> with TickerProviderStateMixin {
  late AnimationController _listAnimationController;
  bool _isLoading = true;
  
  // قائمة افتراضية من الإشعارات للاختبار
  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'طلب خدمة جديد',
      'body': 'تم قبول طلب الخدمة رقم #5621 وسيتم التواصل معك قريباً',
      'time': 'منذ 20 دقيقة',
      'isRead': false,
      'icon': Icons.check_circle,
      'iconColor': Colors.green,
    },
    {
      'title': 'تذكير بموعد',
      'body': 'لديك موعد مع الصنايعي أحمد محمد غداً الساعة 10 صباحاً',
      'time': 'منذ 3 ساعات',
      'isRead': false,
      'icon': Icons.calendar_today,
      'iconColor': Colors.blue,
    },
    {
      'title': 'تقييم الخدمة',
      'body': 'شاركنا رأيك في الخدمة التي قدمها الصنايعي خالد إبراهيم',
      'time': 'منذ يومين',
      'isRead': true,
      'icon': Icons.star,
      'iconColor': Colors.amber,
    },
    {
      'title': 'خصم جديد',
      'body': 'احصل على خصم 15% على طلبك التالي باستخدام كود: WELCOME15',
      'time': 'منذ 3 أيام',
      'isRead': true,
      'icon': Icons.local_offer,
      'iconColor': Colors.purple,
    },
    {
      'title': 'تحديث التطبيق',
      'body': 'تم إضافة ميزات جديدة في التطبيق، قم بتحميل أحدث إصدار',
      'time': 'منذ أسبوع',
      'isRead': true,
      'icon': Icons.system_update,
      'iconColor': Colors.grey,
    },
  ];

  @override
  void initState() {
    super.initState();
    
    _listAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    // محاكاة تحميل البيانات
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _listAnimationController.forward();
      }
    });
  }
  
  @override
  void dispose() {
    _listAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          // زر حذف جميع الإشعارات
          IconButton(
            onPressed: _notifications.isNotEmpty
                ? () => _showClearConfirmDialog()
                : null,
            icon: const Icon(Icons.delete_sweep),
          ),
        ],
      ),
      backgroundColor: AppTheme.backgroundColor,
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            return _buildNotificationsList();
          } else {
            return _buildUnauthenticatedView();
          }
        },
      ),
    );
  }
  
  Widget _buildNotificationsList() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
        ),
      );
    }
    
    if (_notifications.isEmpty) {
      return _buildEmptyState();
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        final notification = _notifications[index];
        
        return AnimatedBuilder(
          animation: _listAnimationController,
          builder: (context, child) {
            final itemDelayedAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: _listAnimationController,
                curve: Interval(
                  (1 / _notifications.length) * index,
                  (1 / _notifications.length) * (index + 1),
                  curve: Curves.easeOut,
                ),
              ),
            );
            
            return Opacity(
              opacity: itemDelayedAnimation.value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - itemDelayedAnimation.value)),
                child: _buildNotificationCard(notification, index),
              ),
            );
          },
        );
      },
    );
  }
  
  Widget _buildNotificationCard(Map<String, dynamic> notification, int index) {
    final isRead = notification['isRead'] as bool;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isRead ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isRead
            ? BorderSide(color: Colors.grey.shade300)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _notifications[index]['isRead'] = true;
          });
          // يمكن إضافة انتقال لشاشة تفاصيل الإشعار هنا
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (notification['iconColor'] as Color).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  notification['icon'] as IconData,
                  color: notification['iconColor'] as Color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification['title'] as String,
                            style: TextStyle(
                              fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                              fontSize: 16,
                              color: isRead ? AppTheme.textMedium : AppTheme.textDark,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification['body'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMedium,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notification['time'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMedium.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد إشعارات',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ستظهر هنا جميع التنبيهات المتعلقة بطلباتك',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textMedium,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildUnauthenticatedView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.login,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'لم تقم بتسجيل الدخول',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'قم بتسجيل الدخول لعرض الإشعارات',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textMedium,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('تسجيل الدخول'),
          ),
        ],
      ),
    );
  }
  
  void _showClearConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الإشعارات'),
        content: const Text('هل تريد حذف جميع الإشعارات؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _notifications.clear();
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
} 