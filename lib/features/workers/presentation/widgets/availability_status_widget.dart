import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class AvailabilityStatusWidget extends StatelessWidget {
  final bool isAvailable;
  final bool isLoading;
  final Function(bool) onToggle;
  final AnimationController animationController;

  const AvailabilityStatusWidget({
    Key? key,
    required this.isAvailable,
    this.isLoading = false,
    required this.onToggle,
    required this.animationController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // تحديث حالة الرسوم المتحركة عند تغير حالة التواجد
    if (isAvailable && animationController.status != AnimationStatus.completed) {
      animationController.forward();
    } else if (!isAvailable && animationController.status != AnimationStatus.dismissed) {
      animationController.reverse();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isAvailable ? AppTheme.successColor.withOpacity(0.1) : AppTheme.errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAvailable ? AppTheme.successColor : AppTheme.errorColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isAvailable ? AppTheme.successColor : AppTheme.errorColor).withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: animationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: animationController.value * 2 * 3.14159,
                child: Icon(
                  isAvailable ? Icons.check_circle : Icons.do_not_disturb_on,
                  color: isAvailable ? AppTheme.successColor : AppTheme.errorColor,
                  size: 24,
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.8, end: 1.0),
            duration: const Duration(milliseconds: 300),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Text(
                  isAvailable ? 'أنت متاح الآن للعمل' : 'غير متاح للعمل حاليًا',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isAvailable ? AppTheme.successColor : AppTheme.errorColor,
                  ),
                ),
              );
            },
          ),
          const Spacer(),
          if (isLoading)
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isAvailable ? AppTheme.successColor : AppTheme.errorColor,
                ),
              ),
            )
          else
            Switch(
              value: isAvailable,
              onChanged: isLoading ? null : onToggle,
              activeColor: AppTheme.successColor,
              inactiveThumbColor: AppTheme.errorColor,
            ),
        ],
      ),
    );
  }
} 