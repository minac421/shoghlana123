import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/order_model.dart';

class OrderTimeline extends StatelessWidget {
  final OrderModel order;

  const OrderTimeline({
    Key? key,
    required this.order,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTimelineItem(
              icon: Icons.add_circle_outline,
              title: 'تم إنشاء الطلب',
              time: _formatDateTime(order.date),
              isCompleted: true,
              isFirst: true,
            ),
            if (order.acceptedDate != null)
              _buildTimelineItem(
                icon: Icons.check_circle_outline,
                title: 'تم قبول الطلب',
                time: _formatDateTime(order.acceptedDate!),
                isCompleted: true,
              ),
            if (order.isNegotiating)
              _buildTimelineItem(
                icon: Icons.handshake,
                title: 'جاري التفاوض على السعر',
                time: 'الآن',
                isCompleted: false,
                isActive: true,
              ),
            if (order.isPriceAgreed)
              _buildTimelineItem(
                icon: Icons.check_circle,
                title: 'تم الاتفاق على السعر',
                time: 'تم',
                isCompleted: true,
              ),
            if (order.startedDate != null)
              _buildTimelineItem(
                icon: Icons.play_circle_outline,
                title: 'بدء العمل',
                time: _formatDateTime(order.startedDate!),
                isCompleted: true,
              ),
            if (order.isActive && !order.isCompleted)
              _buildTimelineItem(
                icon: Icons.work_outline,
                title: 'جاري تنفيذ العمل',
                time: 'الآن',
                isCompleted: false,
                isActive: true,
              ),
            if (order.completionDate != null)
              _buildTimelineItem(
                icon: Icons.task_alt,
                title: 'تم إكمال العمل',
                time: _formatDateTime(order.completionDate!),
                isCompleted: true,
              ),
            if (order.paymentDate != null)
              _buildTimelineItem(
                icon: Icons.payment,
                title: 'تم الدفع',
                time: _formatDateTime(order.paymentDate!),
                isCompleted: true,
                isLast: true,
              ),
            if (order.isCancelled)
              _buildTimelineItem(
                icon: Icons.cancel_outlined,
                title: 'تم إلغاء الطلب',
                time: 'تم الإلغاء',
                isCompleted: false,
                isCancelled: true,
                isLast: true,
              ),
            if (order.isRejected)
              _buildTimelineItem(
                icon: Icons.close_outlined,
                title: 'تم رفض الطلب',
                time: 'تم الرفض',
                isCompleted: false,
                isCancelled: true,
                isLast: true,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String title,
    required String time,
    required bool isCompleted,
    bool isActive = false,
    bool isCancelled = false,
    bool isFirst = false,
    bool isLast = false,
  }) {
    Color iconColor;
    Color lineColor;

    if (isCancelled) {
      iconColor = AppTheme.errorColor;
      lineColor = AppTheme.errorColor.withOpacity(0.3);
    } else if (isCompleted) {
      iconColor = AppTheme.successColor;
      lineColor = AppTheme.successColor.withOpacity(0.3);
    } else if (isActive) {
      iconColor = AppTheme.primaryColor;
      lineColor = AppTheme.primaryColor.withOpacity(0.3);
    } else {
      iconColor = AppTheme.textLight;
      lineColor = AppTheme.textLight.withOpacity(0.3);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: iconColor,
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                size: 16,
                color: iconColor,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: lineColor,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isActive ? AppTheme.primaryColor : AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMedium,
                  ),
                ),
                if (!isLast) const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final formatter = DateFormat('dd/MM/yyyy HH:mm', 'ar');
    return formatter.format(dateTime);
  }
}
