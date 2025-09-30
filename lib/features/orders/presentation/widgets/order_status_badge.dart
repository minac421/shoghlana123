import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/order_model.dart';

class OrderStatusBadge extends StatelessWidget {
  final OrderStatus? status;
  final double? fontSize;

  const OrderStatusBadge({
    Key? key,
    required this.status,
    this.fontSize,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String statusText;
    IconData statusIcon;

    // تحديد الألوان والنص والأيقونة حسب الحالة
    switch (status) {
      case OrderStatus.pending:
        backgroundColor = AppTheme.warningColor.withOpacity(0.1);
        textColor = AppTheme.warningColor;
        statusText = "قيد الانتظار";
        statusIcon = Icons.hourglass_top;
        break;
      case OrderStatus.active:
        backgroundColor = AppTheme.primaryColor.withOpacity(0.05);
        textColor = AppTheme.primaryColor;
        statusText = "جاري";
        statusIcon = Icons.engineering;
        break;
      case OrderStatus.completed:
        backgroundColor = AppTheme.successColor.withOpacity(0.1);
        textColor = AppTheme.successColor;
        statusText = "مكتمل";
        statusIcon = Icons.check_circle;
        break;
      case OrderStatus.paid:
        backgroundColor = AppTheme.successColor.withOpacity(0.1);
        textColor = AppTheme.successColor;
        statusText = "تم الدفع";
        statusIcon = Icons.payments_outlined;
        break;
      case OrderStatus.cancelled:
        backgroundColor = AppTheme.errorColor.withOpacity(0.1);
        textColor = AppTheme.errorColor;
        statusText = "ملغي";
        statusIcon = Icons.cancel;
        break;
      case OrderStatus.rejected:
        backgroundColor = AppTheme.errorColor.withOpacity(0.1);
        textColor = AppTheme.errorColor;
        statusText = "مرفوض";
        statusIcon = Icons.block;
        break;
      case OrderStatus.negotiating:
        backgroundColor = const Color(0xFFFF5722).withOpacity(0.1);
        textColor = const Color(0xFFFF5722);
        statusText = "قيد التفاوض";
        statusIcon = Icons.handshake;
        break;
      case OrderStatus.priceAgreed:
        backgroundColor = const Color(0xFF8BC34A).withOpacity(0.1);
        textColor = const Color(0xFF8BC34A);
        statusText = "تم الاتفاق على السعر";
        statusIcon = Icons.check_circle_outline;
        break;
      default:
        backgroundColor = AppTheme.dividerColor;
        textColor = AppTheme.textMedium;
        statusText = "غير معروف";
        statusIcon = Icons.help_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withOpacity(0.5),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusIcon,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: TextStyle(
              fontSize: fontSize ?? 12,
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
