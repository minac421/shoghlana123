import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../orders/presentation/pages/create_order_page.dart';

class ServiceDetailsPage extends StatefulWidget {
  final Map<String, dynamic> service;
  
  const ServiceDetailsPage({
    Key? key,
    required this.service,
  }) : super(key: key);

  @override
  State<ServiceDetailsPage> createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 100 && !_showAppBarTitle) {
        setState(() {
          _showAppBarTitle = true;
        });
      } else if (_scrollController.offset <= 100 && _showAppBarTitle) {
        setState(() {
          _showAppBarTitle = false;
        });
      }
    });
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.service['title'];
    final icon = widget.service['icon'];
    final color = widget.service['color'];
    final category = widget.service['category'];
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App Bar المخصص بتصميم عصري
            SliverAppBar(
              expandedHeight: 240.0,
              floating: false,
              pinned: true,
              backgroundColor: color,
              foregroundColor: Colors.white,
              title: AnimatedOpacity(
                opacity: _showAppBarTitle ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 250),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        color,
                        color.withOpacity(0.8),
                      ],
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // زخارف خلفية متحركة
                      Positioned(
                        right: -30,
                        bottom: 0,
                        child: ShaderMask(
                          shaderCallback: (bounds) => LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withOpacity(0.3),
                              Colors.white.withOpacity(0.1),
                            ],
                          ).createShader(bounds),
                        child: Icon(
                          icon,
                            size: 220,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      
                      // معلومات الخدمة بتصميم أفضل
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                            ),
                            child: Icon(
                              icon,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                            const SizedBox(height: 20),
                          Text(
                            title,
                            style: const TextStyle(
                                fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withOpacity(0.95),
                                ),
                              ),
                            ),
                          ],
                          ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // محتوى صفحة التفاصيل بتصميم عصري
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // بطاقة طلب الخدمة
                    _buildRequestCard(),
                    
                    const SizedBox(height: 24),
                    
                    // وصف الخدمة
                    _buildSectionTitle('وصف الخدمة'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                      'هذه الخدمة تقدم ${title} احترافية على يد أمهر الصنايعية والفنيين. تشمل الخدمة الكشف والتشخيص والإصلاح بأعلى جودة وأقل تكلفة.',
                      style: TextStyle(
                          fontSize: 15,
                          color: AppTheme.textMedium,
                          height: 1.6,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // ما تتضمنه الخدمة
                    _buildSectionTitle('ما تتضمنه الخدمة'),
                    const SizedBox(height: 12),
                    _buildServiceFeature(
                      icon: Icons.timer_outlined,
                      title: 'وقت استجابة سريع',
                      subtitle: 'وصول الفني خلال 60 دقيقة كحد أقصى',
                    ),
                    _buildServiceFeature(
                      icon: Icons.verified_outlined,
                      title: 'ضمان الخدمة',
                      subtitle: 'ضمان على الخدمة لمدة 30 يوم',
                    ),
                    _buildServiceFeature(
                      icon: Icons.payments_outlined,
                      title: 'سعر تنافسي',
                      subtitle: 'أفضل سعر مقارنة بالخدمات المماثلة',
                    ),
                    _buildServiceFeature(
                      icon: Icons.support_agent_outlined,
                      title: 'دعم فني متواصل',
                      subtitle: 'مساعدة على مدار الساعة طوال أيام الأسبوع',
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // أفضل الصنايعية في هذه الخدمة
                    _buildSectionTitle('أفضل الصنايعية المتاحين'),
                    const SizedBox(height: 12),
                    _buildWorkersList(),
                    
                    const SizedBox(height: 24),
                    
                    // تقييمات العملاء
                    _buildSectionTitle('تقييمات العملاء'),
                    const SizedBox(height: 12),
                    _buildReviewsList(),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () => _showServiceRequestDialog(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 500),
                builder: (context, value, child) {
                  return Transform.rotate(
                    angle: value * 0.5,
                    child: const Icon(
                      Icons.handyman,
                      size: 22,
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              const Text(
                'طلب الخدمة الآن',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // تصميم عنوان القسم بشكل عصري
  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppTheme.textDark,
          ),
        ),
      ],
    );
  }
  
  // بطاقة طلب الخدمة بتصميم عصري
  Widget _buildRequestCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppTheme.primaryColor,
            AppTheme.deepBlue,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.motorcycle_rounded,
                  color: Colors.white,
                  size: 28,
              ),
          ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اطلب الخدمة الآن',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                ),
              ),
                    const SizedBox(height: 4),
                    Text(
                      'فني محترف خلال دقائق',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                ),
              ),
            ],
          ),
              ),
              BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  if (state.isAuthenticated) {
                    return const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 18,
                    );
                  } 
                  return Container();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // مميزات الخدمة بتصميم عصري
  Widget _buildServiceFeature({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryColor,
              size: 22,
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
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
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
  
  // الحوار عند طلب الخدمة
  void _showServiceRequestDialog(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    
    if (authState.isAuthenticated) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CreateOrderPage(
            serviceName: widget.service['title'],
          ),
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.login_rounded,
                color: AppTheme.primaryColor,
              ),
              SizedBox(width: 8),
              Text(
                'تسجيل الدخول مطلوب',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
          content: const Text(
            'يرجى تسجيل الدخول أو إنشاء حساب للاستمرار في طلب الخدمة',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.textMedium,
                    ),
                    child: const Text('إلغاء'),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamed('/login');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('تسجيل الدخول'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
  }
  
  // قائمة الصنايعية
  Widget _buildWorkersList() {
    return SizedBox(
      height: 170,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            width: 130,
            margin: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  child: const Icon(
                    Icons.person,
                    color: AppTheme.primaryColor,
                    size: 35,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'أحمد محمد',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '4.8',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMedium,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  ],
                    ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'متاح الآن',
                      style: TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      ),
                    ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  // قائمة التقييمات
  Widget _buildReviewsList() {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    radius: 20,
                    child: Text(
                      'ع${index + 1}',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'عميل ${index + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppTheme.textDark,
                              ),
                            ),
                            Text(
                          'منذ ${(index + 1) * 2} أيام',
                              style: TextStyle(
                                fontSize: 12,
                            color: AppTheme.textLight,
                            ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: List.generate(
                      5,
                      (starIndex) => Icon(
                        starIndex < 5 - index ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'خدمة ممتازة وسريعة، الفني كان محترف ومتعاون. أنصح بشدة بالتعامل مع هذه الخدمة.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMedium,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}