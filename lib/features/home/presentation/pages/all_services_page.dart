import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../pages/service_details_page.dart';

class AllServicesPage extends StatefulWidget {
  const AllServicesPage({Key? key}) : super(key: key);

  @override
  State<AllServicesPage> createState() => _AllServicesPageState();
}

class _AllServicesPageState extends State<AllServicesPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  
  // قائمة فئات الخدمات
  final List<String> _categories = [
    'الحرف المتخصصة',
    'صيانة أجهزة',
    'صيانة سيارات',
    'نقل وتوصيل',
    'دروس خصوصية',
    'خدمات منزلية',
    'العمالة اليومية',
    'خدمات أخرى',
  ];
  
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // الحصول على الخدمات المصفاة حسب الفئة
  List<Map<String, dynamic>> _getFilteredServices(String category) {
    if (_searchQuery.isEmpty) {
      return _allServices.where((service) => service['category'] == category).toList();
    } else {
      return _allServices
          .where((service) => 
              service['category'] == category && 
              service['title'].toString().contains(_searchQuery))
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'جميع الخدمات',
          style: TextStyle(
            color: AppTheme.textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(85),
          child: Column(
            children: [
              // مربع البحث
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'ابحث عن خدمة...',
                    prefixIcon: Icon(Icons.search, color: AppTheme.primaryColor, size: 20),
                    filled: true,
                    fillColor: AppTheme.backgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppTheme.dividerColor,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppTheme.primaryColor,
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 14,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              
              // شريط الفئات
              TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: AppTheme.textMedium,
                indicatorColor: AppTheme.primaryColor,
                indicatorWeight: 3,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                unselectedLabelStyle: const TextStyle(fontSize: 12),
                tabs: _categories.map((category) => Tab(text: category)).toList(),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: AppTheme.backgroundColor,
      body: TabBarView(
        controller: _tabController,
        children: _categories.map((category) {
          return _buildServiceGrid(category);
        }).toList(),
      ),
    );
  }

  // بناء شبكة الخدمات لكل فئة
  Widget _buildServiceGrid(String category) {
    final services = _getFilteredServices(category);

    if (services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 40,
              color: AppTheme.textMedium.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            Text(
              'لم يتم العثور على خدمات',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textMedium,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'جرب البحث بكلمات مختلفة',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMedium,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.1,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        
        return Material(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
          elevation: 1,
          shadowColor: AppTheme.textDark.withOpacity(0.1),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ServiceDetailsPage(service: service),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.dividerColor,
                  width: 0.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (service['color'] as Color).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      service['icon'] as IconData,
                      size: 22,
                      color: service['color'] as Color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    service['title'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
} 