import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/notification_repository.dart';
import 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepository _notificationRepository;

  NotificationCubit({
    required NotificationRepository notificationRepository,
  })  : _notificationRepository = notificationRepository,
        super(const NotificationState());

  Future<void> fetchNotifications() async {
    try {
      emit(state.copyWith(status: NotificationStatus.loading));

      final notifications = await _notificationRepository.getNotifications();
      final unreadCount = await _notificationRepository.getUnreadCount();

      emit(state.copyWith(
        status: NotificationStatus.loaded,
        notifications: notifications,
        unreadCount: unreadCount,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NotificationStatus.error,
        errorMessage: 'فشل في تحميل الإشعارات: ${e.toString()}',
      ));
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      final success = await _notificationRepository.markAsRead(notificationId);
      if (success) {
        final updatedNotifications = state.notifications.map((notification) {
          if (notification.id == notificationId) {
            return notification.copyWith(isRead: true);
          }
          return notification;
        }).toList();
        
        emit(state.copyWith(
          notifications: updatedNotifications,
          unreadCount: state.unreadCount - 1,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: NotificationStatus.error,
        errorMessage: 'فشل في تحديث حالة الإشعار: ${e.toString()}',
      ));
    }
  }

  Future<void> markAllAsRead() async {
    try {
      emit(state.copyWith(status: NotificationStatus.loading));

      final success = await _notificationRepository.markAllAsRead();
      if (success) {
        final updatedNotifications = state.notifications.map((notification) {
          return notification.copyWith(isRead: true);
        }).toList();
        
        emit(state.copyWith(
          status: NotificationStatus.loaded,
          notifications: updatedNotifications,
          unreadCount: 0,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: NotificationStatus.error,
        errorMessage: 'فشل في تحديث حالة الإشعارات: ${e.toString()}',
      ));
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      final success = await _notificationRepository.deleteNotification(notificationId);
      if (success) {
        final notification = state.notifications.firstWhere(
          (notification) => notification.id == notificationId,
          orElse: () => throw Exception('لم يتم العثور على الإشعار'),
        );
        
        final updatedNotifications = state.notifications
            .where((notification) => notification.id != notificationId)
            .toList();
        
        final newUnreadCount = state.unreadCount - (notification.isRead ? 0 : 1);
        
        emit(state.copyWith(
          notifications: updatedNotifications,
          unreadCount: newUnreadCount < 0 ? 0 : newUnreadCount,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: NotificationStatus.error,
        errorMessage: 'فشل في حذف الإشعار: ${e.toString()}',
      ));
    }
  }

  Future<void> refreshUnreadCount() async {
    try {
      final unreadCount = await _notificationRepository.getUnreadCount();
      emit(state.copyWith(
        unreadCount: unreadCount,
      ));
    } catch (e) {
      // عدم إظهار أخطاء للمستخدم هنا، فقط تحديث سري
    }
  }
} 