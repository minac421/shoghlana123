import 'package:flutter/material.dart';
import 'package:shoglana/core/theme/app_theme.dart';
import 'package:shoglana/core/constants/app_strings.dart';
import 'package:shoglana/features/notifications/domain/models/notification_model.dart';
import 'package:shoglana/features/notifications/presentation/widgets/notification_tile.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // يمكن استخدام هذه المصفوفة كمثال مؤقت قبل ربط البيانات الفعلية
  List<NotificationModel> _mockNotifications = [
    NotificationModel(
      id: '1',
      title: 'طلب جديد',
      body: 'لديك طلب جديد من عميل في منطقة الرياض',
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      type: NotificationType.order,
    ),
    NotificationModel(
      id: '2',
      title: 'رسالة من العميل',
      body: 'أرسل لك أحمد رسالة جديدة بخصوص طلبك السابق',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      type: NotificationType.message,
      isRead: true,
    ),
    NotificationModel(
      id: '3',
      title: 'عرض خاص',
      body: 'استمتع بخصم 15% على الخدمات المميزة لمدة أسبوع!',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      type: NotificationType.promotion,
    ),
    NotificationModel(
      id: '4',
      title: 'تحديث النظام',
      body: 'تم تحديث شروط الاستخدام الخاصة بالتطبيق',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      type: NotificationType.system,
      isRead: true,
    ),
  ];

  void _markAsRead(String id) {
    setState(() {
      final index = _mockNotifications.indexWhere((notification) => notification.id == id);
      if (index != -1) {
        _mockNotifications[index] = _mockNotifications[index].copyWith(isRead: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.notifications),
          centerTitle: true,
          actions: [
            if (_mockNotifications.any((n) => !n.isRead))
              TextButton(
                onPressed: () {
                  setState(() {
                    _mockNotifications = _mockNotifications.map(
                      (notification) => notification.copyWith(isRead: true)
                    ).toList();
                  });
                },
                child: const Text(
                  AppStrings.markAllAsRead,
                  style: TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
        body: _mockNotifications.isEmpty
            ? _buildEmptyState()
            : RefreshIndicator(
                onRefresh: () async {
                  // سيتم استبدال هذا لاحقًا بجلب البيانات من واجهة برمجة التطبيقات
                  await Future.delayed(const Duration(milliseconds: 800));
                },
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _mockNotifications.length,
                  itemBuilder: (context, index) {
                    final notification = _mockNotifications[index];
                    return NotificationTile(
                      notification: notification,
                      onTap: () => _markAsRead(notification.id),
                    );
                  },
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
            color: AppTheme.primaryColor.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            AppStrings.noNotifications,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.youHaveNoNotificationsYet,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
} 