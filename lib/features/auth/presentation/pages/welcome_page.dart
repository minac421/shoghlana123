import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_card.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: TransparentAppBar(
        title: 'شغلانة',
        actions: [
          IconButton(
            icon: Icon(Icons.brightness_4_outlined, color: AppTheme.textMedium),
            onPressed: () {
              // تبديل وضع السمة (مظلم/فاتح)
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.1),
              AppTheme.backgroundColor
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),

                  // شعار وعنوان التطبيق
                  Text(
                    'شغلانة',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'اعثر على صنايعي ماهر بسهولة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'منصة تربط بين الصنايعية والعملاء مباشرة، بدون وسيط وبأسعار معقولة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textMedium,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 48),

                  // أزرار التنقل
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // إنشاء حساب جديد (موحد)
                      UnifiedButton(
                        text: 'إنشاء حساب جديد',
                        icon: Icons.person_add,
                        onPressed: () {
                          Navigator.pushNamed(context, '/unified-register');
                        },
                        type: ButtonType.primary,
                        size: ButtonSize.large,
                      ),

                      const SizedBox(height: 16),

                      // تسجيل الدخول
                      UnifiedButton(
                        text: 'تسجيل الدخول',
                        icon: Icons.login,
                        onPressed: () {
                          Navigator.pushNamed(context, '/login');
                        },
                        type: ButtonType.outlined,
                        size: ButtonSize.large,
                      ),

                      const SizedBox(height: 16),

                      // تصفح كزائر
                      UnifiedButton(
                        text: 'تصفح كزائر',
                        icon: Icons.explore_outlined,
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/home');
                        },
                        type: ButtonType.text,
                        size: ButtonSize.large,
                      ),
                    ],
                  ),

                  const SizedBox(height: 48),

                  // ميزات التطبيق
                  Column(
                    children: [
                      _buildFeatureCard(
                        icon: Icons.group,
                        title: 'تواصل مباشر',
                        description: 'اتصل بمقدم الخدمة مباشرة بدون وسيط',
                      ),
                      const SizedBox(height: 16),
                      _buildFeatureCard(
                        icon: Icons.verified_user,
                        title: 'مقدمي خدمات موثوقين',
                        description: 'جميع مقدمي الخدمات تم التحقق منهم',
                      ),
                      const SizedBox(height: 16),
                      _buildFeatureCard(
                        icon: Icons.attach_money,
                        title: 'أسعار معقولة',
                        description: 'أسعار واضحة ومناسبة للجميع',
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Footer
                  Text(
                    '© 2024 شغلانة. جميع الحقوق محفوظة',
                    style: TextStyle(
                      color: AppTheme.textLight,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return UnifiedCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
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
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
