import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../onboarding_screen.dart';

class OnboardingPage extends StatefulWidget {
  final OnboardingPageData data;

  const OnboardingPage({Key? key, required this.data}) : super(key: key);

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeInOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // بدء التأثير الحركي بعد تحميل الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          // عرض Lottie Animation إذا كان متوفرًا، وإلا استخدم الصورة العادية
          SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: widget.data.lottieAsset != null
                  ? _buildAnimationContainer(size)
                  : _buildImage(size),
            ),
          ),
          const Spacer(),
          
          // العنوان
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  widget.data.title,
            textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
              fontWeight: FontWeight.bold,
                    color: AppTheme.deepBlue,
                    height: 1.3,
                    letterSpacing: -0.5,
                    shadows: [
                      Shadow(
                        blurRadius: 2.0,
                        color: Colors.black.withOpacity(0.1),
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // الوصف
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  widget.data.description,
            textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: AppTheme.textMedium,
                    height: 1.6,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildAnimationContainer(Size size) {
    return Container(
      height: size.height * 0.38,
      width: size.width * 0.88,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: _buildImageContent(size),
    );
  }

  Widget _buildImage(Size size) {
    return Container(
      height: size.height * 0.38,
      width: size.width * 0.88,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: _buildImageContent(size),
      ),
    );
  }

  Widget _buildImageContent(Size size) {
    return Image.asset(
      widget.data.image,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // في حالة عدم وجود الصورة، استخدم أيقونة
        return Container(
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
          Icons.home_repair_service,
                size: 100,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(height: 16),
              Text(
                'شغلانة',
                style: TextStyle(
                  color: AppTheme.deepBlue,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
} 