import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/animations/fade_slide_animation.dart';

class EmptyOrdersView extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  
  const EmptyOrdersView({
    Key? key,
    required this.title,
    required this.message,
    required this.icon,
    this.buttonText,
    this.onButtonPressed,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return FadeSlideAnimation(
      index: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // استخدام أنيميشن بدلاً من الأيقونة الثابتة
            SizedBox(
              width: 200,
              height: 200,
              child: _buildAnimation(),
            ),
            const SizedBox(height: 20),
            // عنوان
            Text(
              title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            // رسالة
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.textMedium,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            
            if (buttonText != null && onButtonPressed != null) ...[
              const SizedBox(height: 32),
              // زر العمل
              ElevatedButton.icon(
                onPressed: onButtonPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 2,
                ),
                icon: Icon(
                  buttonText == 'إنشاء طلب جديد' 
                      ? Icons.add 
                      : Icons.refresh
                ),
                label: Text(
                  buttonText!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildAnimation() {
    // استخدام أيقونة بسيطة بدلاً من Lottie للهواتف الضعيفة
      return _buildFallbackIcon();
  }
  
  Widget _buildFallbackIcon() {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(
        icon,
        size: 70,
        color: AppTheme.primaryColor,
      ),
    );
  }
} 