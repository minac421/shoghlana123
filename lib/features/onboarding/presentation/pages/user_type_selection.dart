import 'package:flutter/material.dart';
import 'package:shoglana/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/colors.dart';
import '../../../../features/auth/presentation/pages/login_page.dart';
import '../../../../features/auth/presentation/pages/client_register_page.dart';
import '../../../../features/auth/presentation/pages/craftsman_register_page.dart';

class UserTypeSelectionScreen extends StatefulWidget {
  static const String routeName = '/user-type-selection';

  const UserTypeSelectionScreen({Key? key}) : super(key: key);

  @override
  State<UserTypeSelectionScreen> createState() => _UserTypeSelectionScreenState();
}

class _UserTypeSelectionScreenState extends State<UserTypeSelectionScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.2),
              Colors.white,
            ],
            stops: const [0.0, 0.7],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                
                // العنوان
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _animationController,
                      child: child,
                    );
                  },
                  child: Text(
                    'إنت مين فينا؟',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepBlue,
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
                
                const SizedBox(height: 12),
                
                // وصف الاختيار
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _animationController,
                      child: child,
                    );
                  },
                  child: Text(
                    'اختار نوع حسابك عشان نقدر نساعدك بطريقة أفضل',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textMedium,
                      height: 1.4,
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // خيارات نوع المستخدم
                Expanded(
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return ScaleTransition(
                        scale: _scaleAnimation,
                        child: child,
                      );
                    },
                    child: Row(
                      children: [
                        // عميل
                        Expanded(
                          child: _UserTypeCard(
                            tag: 'client_card',
                            title: 'عميل',
                            icon: Icons.person,
                            description: 'عايز أطلب خدمة صيانة',
                            onTap: () => _navigateToClientRegister(context),
                          ),
                        ),
                        
                        const SizedBox(width: 16),
                        
                        // صنايعي
                        Expanded(
                          child: _UserTypeCard(
                            tag: 'worker_card',
                            title: 'صنايعي',
                            icon: Icons.handyman,
                            description: 'عايز أقدم خدماتي للعملاء',
                            onTap: () => _navigateToCraftsmanRegister(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // خيار تسجيل الدخول
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _animationController,
                      child: child,
                    );
                  },
                  child: TextButton(
                    onPressed: () => _navigateToLogin(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'عندي حساب فعلاً، عايز أدخل',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // حفظ نوع المستخدم والانتقال إلى صفحة تسجيل العميل
  void _navigateToClientRegister(BuildContext context) async {
    // حفظ نوع المستخدم في التخزين المحلي
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_type', 'client');
    
    if (!context.mounted) return;
    
    // الانتقال إلى صفحة تسجيل العميل
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const ClientRegisterPage(),
      ),
    );
  }

  // الانتقال إلى صفحة تسجيل الصنايعي
  void _navigateToCraftsmanRegister(BuildContext context) async {
    // حفظ نوع المستخدم في التخزين المحلي
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_type', 'worker');
    
    if (!context.mounted) return;
    
    // الانتقال إلى صفحة تسجيل الصنايعي
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const CraftsmanRegisterPage(),
      ),
    );
  }

  // الانتقال إلى صفحة تسجيل الدخول
  void _navigateToLogin(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
    );
  }
}

// بطاقة نوع المستخدم
class _UserTypeCard extends StatefulWidget {
  final String tag;
  final String title;
  final IconData icon;
  final String description;
  final VoidCallback onTap;

  const _UserTypeCard({
    Key? key,
    required this.tag,
    required this.title,
    required this.icon,
    required this.description,
    required this.onTap,
  }) : super(key: key);

  @override
  State<_UserTypeCard> createState() => _UserTypeCardState();
}

class _UserTypeCardState extends State<_UserTypeCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() {
      _isPressed = true;
    });
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() {
      _isPressed = false;
    });
    _controller.reverse();
  }

  void _onTapCancel() {
    setState(() {
      _isPressed = false;
    });
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Hero(
          tag: widget.tag,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _isPressed 
                    ? AppTheme.primaryColor.withOpacity(0.4)
                    : AppTheme.primaryColor.withOpacity(0.2),
                  blurRadius: _isPressed ? 10 : 15,
                  spreadRadius: _isPressed ? 0 : 1,
                  offset: _isPressed 
                    ? const Offset(0, 4)
                    : const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // أيقونة نوع المستخدم
                  TweenAnimationBuilder(
                    tween: ColorTween(
                      begin: AppTheme.primaryColor,
                      end: _isPressed ? AppTheme.deepBlue : AppTheme.primaryColor,
                    ),
                    duration: const Duration(milliseconds: 200),
                    builder: (context, Color? color, child) {
                      return Icon(
                        widget.icon,
                        size: 55,
                        color: color,
                      );
                    }
                  ),
                  
                  const SizedBox(height: 14),
                  
                  // عنوان نوع المستخدم
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepBlue,
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // وصف نوع المستخدم
                  Text(
                    widget.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textMedium,
                      height: 1.2,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // زر الاختيار
                  TweenAnimationBuilder(
                    tween: ColorTween(
                      begin: AppTheme.primaryColor.withOpacity(0.1),
                      end: _isPressed ? AppTheme.primaryColor.withOpacity(0.2) : AppTheme.primaryColor.withOpacity(0.1),
                    ),
                    duration: const Duration(milliseconds: 200),
                    builder: (context, Color? bgColor, child) {
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: _isPressed
                              ? AppTheme.primaryColor.withOpacity(0.7)
                              : AppTheme.primaryColor.withOpacity(0.5),
                          ),
                        ),
                        child: Text(
                          'اختار',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: _isPressed ? AppTheme.deepBlue : AppTheme.primaryColor,
                          ),
                        ),
                      );
                    }
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
} 