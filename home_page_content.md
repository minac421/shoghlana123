# محتويات صفحة الـ HomePage في تطبيق شغلانة

هذا الملف يحتوي على كود صفحة الـ HomePage الأصلية من تطبيق شغلانة. تم حفظ محتوى الصفحة هنا قبل إعادة بنائها.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math' as math;
import '../../../../core/constants/assets.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/constants/strings.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../widgets/category_card.dart';
import '../widgets/featured_worker_card.dart';
import '../widgets/promotional_banner.dart';
import '../pages/service_details_page.dart';
import '../pages/notifications_page.dart';
import '../../../orders/presentation/pages/create_order_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late final TextEditingController _searchController;
  final PageController _sliderController = PageController();
  int _currentSliderIndex = 0;
  int? _selectedServiceIndex;
  
  // تعريف متحكمات الرسوم المتحركة
  late AnimationController _searchAnimation;
  late AnimationController _subtitleAnimation;
  late AnimationController _iconAnimation;
  late AnimationController _pulsateAnimation;
  
  // فئات الخدمات
  final List<String> _serviceCategories = [
    'الحرف المتخصصة',
    'صيانة أجهزة',
    'صيانة سيارات',
    'نقل وتوصيل',
    'دروس خصوصية',
    'خدمات منزلية',
    'العمالة اليومية',
    'خدمات أخرى',
  ];
  
  // الفئة المحددة حالياً
  String _selectedCategory = 'الحرف المتخصصة';
  
  // القائمة الكاملة للخدمات
  final List<Map<String, dynamic>> _allServices = [
    // الحرف المتخصصة
    {'icon': Icons.plumbing, 'title': 'سباكة', 'color': Colors.blue, 'category': 'الحرف المتخصصة'},
    {'icon': Icons.electrical_services, 'title': 'كهرباء', 'color': Colors.amber, 'category': 'الحرف المتخصصة'},
    {'icon': Icons.carpenter, 'title': 'نجارة', 'color': Colors.brown, 'category': 'الحرف المتخصصة'},
    {'icon': Icons.format_paint, 'title': 'دهان', 'color': Colors.green, 'category': 'الحرف المتخصصة'},
    {'icon': Icons.bubble_chart, 'title': 'سيراميك', 'color': Colors.indigo, 'category': 'الحرف المتخصصة'},
    {'icon': Icons.dashboard_customize, 'title': 'جبس', 'color': Colors.grey, 'category': 'الحرف المتخصصة'},
    {'icon': Icons.ac_unit, 'title': 'تكييف', 'color': Colors.lightBlue, 'category': 'الحرف المتخصصة'},
    {'icon': Icons.window, 'title': 'ألوميتال', 'color': Colors.blueGrey, 'category': 'الحرف المتخصصة'},
    
    // صيانة أجهزة
    {'icon': Icons.phone_android, 'title': 'صيانة موبايل', 'color': Colors.teal, 'category': 'صيانة أجهزة'},
    {'icon': Icons.computer, 'title': 'صيانة كمبيوتر', 'color': Colors.blue, 'category': 'صيانة أجهزة'},
    {'icon': Icons.home, 'title': 'صيانة أجهزة منزلية', 'color': Colors.orange, 'category': 'صيانة أجهزة'},
    {'icon': Icons.tv, 'title': 'تصليح تلفزيونات', 'color': Colors.red, 'category': 'صيانة أجهزة'},
    {'icon': Icons.router, 'title': 'تركيب دش', 'color': Colors.deepPurple, 'category': 'صيانة أجهزة'},
    
    // صيانة سيارات
    {'icon': Icons.car_repair, 'title': 'ميكانيكا', 'color': Colors.red, 'category': 'صيانة سيارات'},
    {'icon': Icons.electrical_services, 'title': 'كهرباء سيارات', 'color': Colors.amber, 'category': 'صيانة سيارات'},
    {'icon': Icons.lock, 'title': 'سمكرة ودهان', 'color': Colors.orange, 'category': 'صيانة سيارات'},
    {'icon': Icons.tire_repair, 'title': 'إصلاح إطارات', 'color': Colors.grey, 'category': 'صيانة سيارات'},
    {'icon': Icons.local_car_wash, 'title': 'غسيل وتلميع', 'color': Colors.blue, 'category': 'صيانة سيارات'},
    
    // نقل وتوصيل
    {'icon': Icons.chair, 'title': 'نقل أثاث', 'color': Colors.purple, 'category': 'نقل وتوصيل'},
    {'icon': Icons.fastfood, 'title': 'توصيل طلبات', 'color': Colors.orange, 'category': 'نقل وتوصيل'},
    {'icon': Icons.local_shipping, 'title': 'نقل بضائع', 'color': Colors.indigo, 'category': 'نقل وتوصيل'},
    {'icon': Icons.directions_car, 'title': 'مشاوير خاصة', 'color': Colors.teal, 'category': 'نقل وتوصيل'},
    {'icon': Icons.inventory_2, 'title': 'توصيل طرود', 'color': Colors.deepPurple, 'category': 'نقل وتوصيل'},
    
    // دروس خصوصية
    {'icon': Icons.calculate, 'title': 'رياضيات', 'color': Colors.red, 'category': 'دروس خصوصية'},
    {'icon': Icons.language, 'title': 'لغة عربية', 'color': Colors.green, 'category': 'دروس خصوصية'},
    {'icon': Icons.language, 'title': 'لغة إنجليزية', 'color': Colors.blue, 'category': 'دروس خصوصية'},
    {'icon': Icons.science, 'title': 'علوم', 'color': Colors.amber, 'category': 'دروس خصوصية'},
    {'icon': Icons.code, 'title': 'برمجة', 'color': Colors.teal, 'category': 'دروس خصوصية'},
    {'icon': Icons.account_balance, 'title': 'محاسبة', 'color': Colors.deepPurple, 'category': 'دروس خصوصية'},
    
    // خدمات منزلية
    {'icon': Icons.cleaning_services, 'title': 'تنظيف', 'color': Colors.cyan, 'category': 'خدمات منزلية'},
    {'icon': Icons.food_bank, 'title': 'طبخ', 'color': Colors.orange, 'category': 'خدمات منزلية'},
    {'icon': Icons.elderly, 'title': 'رعاية مسنين', 'color': Colors.teal, 'category': 'خدمات منزلية'},
    {'icon': Icons.child_care, 'title': 'رعاية أطفال', 'color': Colors.pink, 'category': 'خدمات منزلية'},
    {'icon': Icons.local_laundry_service, 'title': 'غسيل وكي', 'color': Colors.blue, 'category': 'خدمات منزلية'},
    {'icon': Icons.eco, 'title': 'بستنة', 'color': Colors.green, 'category': 'خدمات منزلية'},
    
    // العمالة اليومية
    {'icon': Icons.construction, 'title': 'عمال بناء', 'color': Colors.brown, 'category': 'العمالة اليومية'},
    {'icon': Icons.cut, 'title': 'حمالين', 'color': Colors.orange, 'category': 'العمالة اليومية'},
    {'icon': Icons.people, 'title': 'عتالة', 'color': Colors.indigo, 'category': 'العمالة اليومية'},
    {'icon': Icons.brush, 'title': 'تشطيبات', 'color': Colors.purple, 'category': 'العمالة اليومية'},
    {'icon': Icons.format_color_fill, 'title': 'محارة', 'color': Colors.grey, 'category': 'العمالة اليومية'},
    {'icon': Icons.blur_circular, 'title': 'حفر', 'color': Colors.brown, 'category': 'العمالة اليومية'},
    {'icon': Icons.texture, 'title': 'رخام', 'color': Colors.blueGrey, 'category': 'العمالة اليومية'},
    
    // خدمات أخرى
    {'icon': Icons.camera_alt, 'title': 'تصوير', 'color': Colors.purple, 'category': 'خدمات أخرى'},
    {'icon': Icons.design_services, 'title': 'دي جي', 'color': Colors.pink, 'category': 'خدمات أخرى'},
    {'icon': Icons.celebration, 'title': 'تنظيم حفلات', 'color': Colors.red, 'category': 'خدمات أخرى'},
    {'icon': Icons.gavel, 'title': 'خدمات قانونية', 'color': Colors.indigo, 'category': 'خدمات أخرى'},
    {'icon': Icons.home_work, 'title': 'ديكور', 'color': Colors.teal, 'category': 'خدمات أخرى'},
    {'icon': Icons.security, 'title': 'حراسة', 'color': Colors.red, 'category': 'خدمات أخرى'},
  ];
  
  final List<Map<String, dynamic>> _sliderItems = [
    {
      'title': 'خصم 20% على الخدمات',
      'subtitle': 'كود: HOME20 عند الطلب',
      'color': AppColors.blue600,
      'icon': Icons.home_repair_service,
    },
    {
      'title': 'صنايعي متميز بسرعة',
      'subtitle': 'استجابة خلال 30 دقيقة',
      'color': AppColors.warning,
      'icon': Icons.timer,
    },
    {
      'title': 'انضم كصنايعي واكسب',
      'subtitle': 'شبكة الصنايعية المحترفين',
      'color': AppColors.success,
      'icon': Icons.engineering,
    },
  ];
  
  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    
    // تهيئة متحكمات الرسوم المتحركة
    _searchAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    
    _subtitleAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _iconAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    
    _pulsateAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    
    // تأخير وتشغيل الرسوم المتحركة
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _searchAnimation.forward();
      }
    });
    
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _subtitleAnimation.forward();
      }
    });
    
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        _iconAnimation.forward();
      }
    });
    
    // تغيير الشريحة الإعلانية كل 3 ثوان
    Future.delayed(const Duration(milliseconds: 500), () {
      _autoAnimateSlider();
    });
  }
  
  void _autoAnimateSlider() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && _sliderController.hasClients) {
        final nextPage = (_currentSliderIndex + 1) % _sliderItems.length;
        _sliderController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
        _autoAnimateSlider(); // استدعاء متكرر
      }
    });
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _sliderController.dispose();
    _searchAnimation.dispose();
    _subtitleAnimation.dispose();
    _iconAnimation.dispose();
    _pulsateAnimation.dispose();
    super.dispose();
  }

  // (محتوى الكود المتبقي تم اختصاره)
}
```

## مكونات الصفحة الرئيسية

صفحة الرئيسية في تطبيق شغلانة تحتوي على المكونات التالية:

1. **صفحتين مختلفتين** حسب حالة تسجيل الدخول:
   - صفحة للمستخدمين الغير مسجلين (الزوار)
   - صفحة للمستخدمين المسجلين

2. **قسم الترحيب**:
   - رسالة ترحيب مخصصة حسب حالة تسجيل الدخول
   - أيقونة متحركة تظهر بتأثير مرن

3. **مربع البحث**:
   - حقل بحث للعثور على الخدمات
   - متاح للمستخدمين المسجلين فقط

4. **شريط إعلاني متحرك**:
   - يعرض عروض وإعلانات متغيرة
   - يتغير تلقائياً كل بضع ثوان
   - يحتوي على أزرار تفاعلية

5. **قسم الخدمات المتاحة**:
   - عرض شبكي للخدمات المتاحة في التطبيق
   - مقسمة حسب فئات متعددة
   - كل خدمة تعرض بأيقونة ولون مميز

6. **قسم تشجيع تسجيل الدخول** (للزوار فقط):
   - مربع يشجع الزوار على إنشاء حساب أو تسجيل الدخول
   - أزرار للانتقال إلى صفحات التسجيل وتسجيل الدخول

7. **زر "اطلب صنايعي" العائم**:
   - زر متحرك يظهر في أسفل الشاشة
   - يفتح نافذة منبثقة لإنشاء طلب خدمة
   - له تأثيرات حركية عند التفاعل معه

8. **نافذة طلب الخدمة**:
   - نافذة منبثقة تظهر عند الضغط على زر "اطلب صنايعي"
   - تحتوي على قوائم الخدمات الأكثر شيوعاً
   - تتيح إنشاء طلب مخصص أو اختيار خدمة موجودة
   - تطلب تسجيل الدخول من المستخدمين الغير مسجلين

9. **تأثيرات حركية متعددة**:
   - تأثيرات ظهور متدرجة للعناصر
   - حركات تفاعلية عند الضغط
   - انتقالات سلسة بين العناصر 