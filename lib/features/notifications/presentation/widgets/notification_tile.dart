import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/models/notification_model.dart';

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const NotificationTile({
    Key? key,
    required this.notification,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: notification.isRead 
            ? null 
            : Theme.of(context).colorScheme.primary.withOpacity(0.08),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNotificationIcon(),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: TextStyle(
                      fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatDateTime(notification.createdAt),
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (!notification.isRead)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 8, right: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationIcon() {
    final Map<NotificationType, IconData> iconMap = {
      NotificationType.order: Icons.shopping_bag_outlined,
      NotificationType.message: Icons.message_outlined,
      NotificationType.promotion: Icons.discount_outlined,
      NotificationType.system: Icons.system_update_outlined,
    };

    final Map<NotificationType, Color> colorMap = {
      NotificationType.order: Colors.blue,
      NotificationType.message: Colors.green,
      NotificationType.promotion: Colors.orange,
      NotificationType.system: Colors.purple,
    };

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorMap[notification.type]?.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconMap[notification.type],
        color: colorMap[notification.type],
        size: 24,
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inSeconds < 60) {
      return 'منذ لحظات';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} ${_arabicMinutes(difference.inMinutes)}';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ${_arabicHours(difference.inHours)}';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} ${_arabicDays(difference.inDays)}';
    } else {
      return DateFormat('dd/MM/yyyy').format(dateTime);
    }
  }
  
  String _arabicMinutes(int minutes) {
    if (minutes == 1) {
      return 'دقيقة';
    } else if (minutes == 2) {
      return 'دقيقتين';
    } else if (minutes >= 3 && minutes <= 10) {
      return 'دقائق';
    } else {
      return 'دقيقة';
    }
  }
  
  String _arabicHours(int hours) {
    if (hours == 1) {
      return 'ساعة';
    } else if (hours == 2) {
      return 'ساعتين';
    } else if (hours >= 3 && hours <= 10) {
      return 'ساعات';
    } else {
      return 'ساعة';
    }
  }
  
  String _arabicDays(int days) {
    if (days == 1) {
      return 'يوم';
    } else if (days == 2) {
      return 'يومين';
    } else {
      return 'أيام';
    }
  }
} 