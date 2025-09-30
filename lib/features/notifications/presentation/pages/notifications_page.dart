import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_empty_state.dart';
import '../../../../core/widgets/unified_loading.dart';
import '../../../../core/constants/strings.dart';
import '../../domain/models/notification_model.dart';
import '../cubit/notification_cubit.dart';
import '../cubit/notification_state.dart';
import '../widgets/notification_tile.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationCubit>().fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: UnifiedAppBar(
        title: AppStrings.notifications,
        actions: [
          BlocBuilder<NotificationCubit, NotificationState>(
            buildWhen: (previous, current) => previous.unreadCount != current.unreadCount,
            builder: (context, state) {
              if (state.unreadCount > 0) {
                return IconButton(
                  onPressed: () => _showMarkAllAsReadDialog(context),
                  icon: const Icon(Icons.done_all),
                  tooltip: 'تعيين الكل كمقروء',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<NotificationCubit, NotificationState>(
        listener: (context, state) {
          if (state.status == NotificationStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'حدث خطأ ما'),
                backgroundColor: AppTheme.errorColor,
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'إعادة المحاولة',
                  textColor: Colors.white,
                  onPressed: () {
                    context.read<NotificationCubit>().fetchNotifications();
                  },
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == NotificationStatus.loading && state.notifications.isEmpty) {
            return const UnifiedLoadingIndicator();
          }

          if (state.notifications.isEmpty) {
            return const EmptyNotificationsState();
          }

          return _buildNotificationsList(state.notifications);
        },
      ),
    );
  }

  Widget _buildNotificationsList(List<NotificationModel> notifications) {
    final today = DateTime.now().toLocal();
    final yesterday = today.subtract(const Duration(days: 1));
    final lastWeek = today.subtract(const Duration(days: 7));
    
    final Map<String, List<NotificationModel>> groupedNotifications = {
      'اليوم': [],
      'الأمس': [],
      'الأسبوع الماضي': [],
      'سابقًا': [],
    };
    
    for (final notification in notifications) {
      final date = notification.createdAt.toLocal();
      if (date.year == today.year && date.month == today.month && date.day == today.day) {
        groupedNotifications['اليوم']!.add(notification);
      } else if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
        groupedNotifications['الأمس']!.add(notification);
      } else if (date.isAfter(lastWeek)) {
        groupedNotifications['الأسبوع الماضي']!.add(notification);
      } else {
        groupedNotifications['سابقًا']!.add(notification);
      }
    }

    return RefreshIndicator(
      onRefresh: () => context.read<NotificationCubit>().fetchNotifications(),
      color: AppTheme.primaryColor,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (final entry in groupedNotifications.entries)
            if (entry.value.isNotEmpty) ...[
              _buildDateHeader(entry.key),
              ...entry.value.map(_buildNotificationTile).toList(),
            ],
        ],
      ),
    );
  }

  Widget _buildDateHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppTheme.textMedium,
        ),
      ),
    );
  }

  Widget _buildNotificationTile(NotificationModel notification) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppTheme.errorColor,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      confirmDismiss: (direction) async {
        return await _showDeleteConfirmationDialog(context);
      },
      onDismissed: (direction) {
        context.read<NotificationCubit>().deleteNotification(notification.id);
      },
      child: NotificationTile(
        notification: notification,
        onTap: () {
          if (!notification.isRead) {
            context.read<NotificationCubit>().markAsRead(notification.id);
          }
          
          // هنا يمكن إضافة المنطق للانتقال إلى صفحة محددة بناءً على نوع الإشعار
          _handleNotificationTap(notification);
        },
      ),
    );
  }

  Future<bool> _showDeleteConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('حذف الإشعار'),
        content: const Text('هل أنت متأكد من رغبتك في حذف هذا الإشعار؟ لا يمكن التراجع عن هذه العملية.'),
        actions: [
          UnifiedButton(
            text: 'إلغاء',
            onPressed: () => Navigator.pop(context, false),
            type: ButtonType.text,
            size: ButtonSize.small,
            fullWidth: false,
          ),
          UnifiedButton(
            text: 'حذف',
            onPressed: () => Navigator.pop(context, true),
            type: ButtonType.danger,
            size: ButtonSize.small,
            fullWidth: false,
          ),
        ],
      ),
    ) ?? false;
  }

  Future<void> _showMarkAllAsReadDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('تعيين الكل كمقروء'),
        content: const Text('هل أنت متأكد من رغبتك في تعيين جميع الإشعارات كمقروءة؟'),
        actions: [
          UnifiedButton(
            text: 'إلغاء',
            onPressed: () => Navigator.pop(context, false),
            type: ButtonType.text,
            size: ButtonSize.small,
            fullWidth: false,
          ),
          UnifiedButton(
            text: 'تأكيد',
            onPressed: () => Navigator.pop(context, true),
            type: ButtonType.primary,
            size: ButtonSize.small,
            fullWidth: false,
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      context.read<NotificationCubit>().markAllAsRead();
    }
  }

  void _handleNotificationTap(NotificationModel notification) {
    switch (notification.type) {
      case NotificationType.order:
        // الانتقال إلى صفحة تفاصيل الطلب
        if (notification.data != null && notification.data!.containsKey('orderId')) {
          final orderId = notification.data!['orderId'];
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('الانتقال إلى صفحة الطلب: $orderId'),
            ),
          );
          // Navigator.pushNamed(context, '/order-details', arguments: orderId);
        }
        break;
      case NotificationType.message:
        // الانتقال إلى صفحة المحادثة
        if (notification.data != null && notification.data!.containsKey('conversationId')) {
          final conversationId = notification.data!['conversationId'];
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('الانتقال إلى المحادثة: $conversationId'),
            ),
          );
          // Navigator.pushNamed(context, '/conversation', arguments: conversationId);
        }
        break;
      case NotificationType.promotion:
        // الانتقال إلى صفحة العروض أو تفاصيل العرض
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الانتقال إلى صفحة العروض'),
          ),
        );
        // Navigator.pushNamed(context, '/promotions');
        break;
      case NotificationType.system:
        // معظم إشعارات النظام لا تتطلب إجراء
        break;
    }
  }
} 