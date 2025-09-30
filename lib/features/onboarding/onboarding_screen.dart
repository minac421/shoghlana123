import 'package:flutter/material.dart';
import 'package:shoglana/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'presentation/widgets/onboarding_page.dart';
import 'presentation/pages/user_type_selection.dart';
import '../../../../core/constants/colors.dart';

class OnboardingScreen extends StatefulWidget {
  static const String routeName = '/onboarding';

  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  bool _isLastPage = false;
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _buttonAnimation;

  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: 'شغلانة - خدمات الصيانة في إيدك',
      description: 'دلوقتي تقدر تطلب أي خدمة صيانة للبيت بكل سهولة ومن غير ما تتعب',
      image: 'assets/images/onboarding_1.png',
      lottieAsset: 'assets/lottie/service_worker.json',
    ),
    OnboardingPageData(
      title: 'عايز صنايعي شاطر؟',
      description: 'إختار الخدمة اللي محتاجها وهنوصلك بأحسن الصنايعية في منطقتك',
      image: 'assets/images/onboarding_2.png', 
      lottieAsset: 'assets/lottie/plumber.json',
    ),
    OnboardingPageData(
      title: 'صنايعي ومحترف في شغلك؟',
      description: 'سجّل معانا واستقبل طلبات من عملاء في منطقتك وزوّد دخلك',
      image: 'assets/images/onboarding_3.png',
      lottieAsset: 'assets/lottie/electrician.json',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _buttonAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticInOut,
      ),
    );
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToUserTypeSelection() async {
    if (!mounted) return;
    
    // تسجيل أن المستخدم قد شاهد شاشات التعريف
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const UserTypeSelectionScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          
          return SlideTransition(position: offsetAnimation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(bottom: 80),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.15),
              Colors.white,
            ],
            stops: const [0.0, 0.7],
          ),
        ),
        child: PageView.builder(
          controller: _pageController,
          itemCount: _pages.length,
          onPageChanged: (index) {
            setState(() {
              _currentIndex = index;
              _isLastPage = index == _pages.length - 1;
            });
          },
          itemBuilder: (context, index) {
            return OnboardingPage(data: _pages[index]);
          },
        ),
      ),
      bottomSheet: Container(
        height: 90,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // زر التخطي
            TextButton(
              onPressed: _navigateToUserTypeSelection,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text(
                'تخطي', 
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              ),
            ),
            
            // مؤشر الصفحات مبسط
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _currentIndex == index ? 20 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: _currentIndex == index 
                        ? AppTheme.primaryColor 
                        : Colors.grey.shade300,
                  ),
                ),
              ),
            ),
            
            // زر التالي أو البدء
            _isLastPage
                ? AnimatedBuilder(
                    animation: _buttonAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _buttonAnimation.value,
                        child: ElevatedButton(
                          onPressed: _navigateToUserTypeSelection,
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: AppTheme.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 5,
                            shadowColor: AppTheme.primaryColor.withOpacity(0.5),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'يلا نبدأ',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                        ),
                      );
                    }
                  )
                : ElevatedButton(
                    onPressed: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: AppTheme.primaryColor,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(14),
                      elevation: 5,
                      shadowColor: AppTheme.primaryColor.withOpacity(0.5),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class OnboardingPageData {
  final String title;
  final String description;
  final String image;
  final String? lottieAsset;

  OnboardingPageData({
    required this.title,
    required this.description,
    required this.image,
    this.lottieAsset,
  });
} 