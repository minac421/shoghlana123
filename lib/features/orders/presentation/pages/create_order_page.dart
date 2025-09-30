import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';

class CreateOrderPage extends StatefulWidget {
  final String? workerId;
  final String? workerName;
  final String? serviceName;

  const CreateOrderPage({
    super.key,
    this.workerId,
    this.workerName,
    this.serviceName,
  });

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _priceController = TextEditingController();

  bool _isLoading = false;
  String? _selectedService;
  bool _isEmergency = false;
  File? _problemImage;
  final ImagePicker _picker = ImagePicker();
  double? _latitude;
  double? _longitude;
  bool _useCurrentLocation = true;

  // الخدمات المتاحة - مصرية أصيلة! 🇪🇬
  final List<Map<String, dynamic>> _services = [
    {
      'name': 'سباكة',
      'icon': Icons.plumbing,
      'color': Colors.blue,
      'desc': 'تسريب، انسداد، تركيبات'
    },
    {
      'name': 'كهرباء',
      'icon': Icons.electrical_services,
      'color': Colors.amber,
      'desc': 'أعطال، تركيبات، صيانة'
    },
    {
      'name': 'نجارة',
      'icon': Icons.carpenter,
      'color': Colors.brown,
      'desc': 'أثاث، أبواب، شبابيك'
    },
    {
      'name': 'دهان',
      'icon': Icons.format_paint,
      'color': Colors.purple,
      'desc': 'دهان، ديكور، معجون'
    },
    {
      'name': 'تكييف',
      'icon': Icons.ac_unit,
      'color': Colors.cyan,
      'desc': 'صيانة، تنظيف، تركيب'
    },
    {
      'name': 'سيراميك',
      'icon': Icons.grid_on,
      'color': Colors.teal,
      'desc': 'تركيب، إصلاح، تجديد'
    },
    {
      'name': 'نظافة',
      'icon': Icons.cleaning_services,
      'color': Colors.green,
      'desc': 'تنظيف عميق، تعقيم'
    },
    {
      'name': 'أجهزة منزلية',
      'icon': Icons.home_repair_service,
      'color': Colors.orange,
      'desc': 'غسالة، ثلاجة، بوتاجاز'
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedService = widget.serviceName;
    if (_useCurrentLocation) {
      _getCurrentLocation();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: BlocConsumer<OrderCubit, OrderState>(
        listener: (context, state) {
          if (state.status == OrderStateStatus.created) {
            _showSuccessSnackBar();
            Navigator.pop(context, true);
          } else if (state.status == OrderStateStatus.error) {
            _showErrorSnackBar(state.errorMessage ?? 'حدث خطأ');
          }
        },
        builder: (context, state) {
          _isLoading = state.status == OrderStateStatus.loading ||
              state.status == OrderStateStatus.creating;
          return BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              if (!authState.isAuthenticated) {
                return _buildLoginRequired();
              }
              return _buildQuickOrderForm();
            },
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _isEmergency ? Colors.red : AppTheme.primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      title: Text(
        _isEmergency ? '🚨 طلب طوارئ' : 'طلب صنايعي',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
    );
  }

  Widget _buildLoginRequired() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, size: 80, color: AppTheme.textMedium),
            const SizedBox(height: 16),
            Text(
              'تسجيل الدخول مطلوب',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'من فضلك سجل دخولك للتواصل مع الصنايعية',
              style: TextStyle(fontSize: 16, color: AppTheme.textMedium),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('تسجيل الدخول',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickOrderForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // الخطوة 1: ما نوع الخدمة المطلوبة؟ 🔧
          _buildServiceSelection(),
          const SizedBox(height: 20),

          // الخطوة 2: نوع الطلب؟ ⚡
          _buildEmergencyToggle(),
          const SizedBox(height: 20),

          // الخطوة 3: وصف المشكلة؟ 📝
          _buildProblemDescription(),
          const SizedBox(height: 20),

          // الخطوة 4: السعر المقترح 💰
          _buildPriceInput(),
          const SizedBox(height: 20),

          // الخطوة 5: صورة المشكلة (اختياري) 📸
          _buildImageUpload(),
          const SizedBox(height: 20),

          // الخطوة 6: فين مكانك؟ 📍
          _buildLocationSection(),
          const SizedBox(height: 32),

          // زر الإرسال السريع! 🚀
          _buildSubmitButton(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildServiceSelection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.build, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text('ما نوع الخدمة المطلوبة؟',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _services.length,
              itemBuilder: (context, index) {
                final service = _services[index];
                final isSelected = _selectedService == service['name'];

                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedService = service['name']),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? service['color'].withOpacity(0.1)
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? service['color']
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(service['icon'],
                            color: service['color'], size: 24),
                        const SizedBox(height: 4),
                        Text(
                          service['name'],
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyToggle() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(_isEmergency ? Icons.flash_on : Icons.schedule,
                    color: _isEmergency ? Colors.red : AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text('نوع الطلب',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // طلب عادي
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isEmergency = false),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: !_isEmergency
                            ? AppTheme.primaryColor.withOpacity(0.1)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: !_isEmergency
                              ? AppTheme.primaryColor
                              : Colors.grey.shade300,
                          width: !_isEmergency ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.schedule, color: AppTheme.primaryColor),
                          const SizedBox(height: 8),
                          const Text('طلب عادي',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const Text('خلال ساعات',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // طلب طوارئ
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isEmergency = true),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _isEmergency
                            ? Colors.red.withOpacity(0.1)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              _isEmergency ? Colors.red : Colors.grey.shade300,
                          width: _isEmergency ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.flash_on, color: Colors.red),
                          const SizedBox(height: 8),
                          const Text('طلب طوارئ',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const Text('خلال دقائق',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_isEmergency) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Colors.red, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'طلبات الطوارئ لها أولوية عالية وقد تحتاج تكلفة إضافية',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.red,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProblemDescription() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.edit, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text('وصف المشكلة',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                hintText:
                    'مثال: تسريب في أنبوب المياه بالمطبخ ويحتاج إصلاح سريع',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      BorderSide(color: AppTheme.primaryColor, width: 2),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              maxLines: 3,
              validator: (value) =>
                  value?.isEmpty == true ? 'من فضلك اكتب وصف المشكلة' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceInput() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.attach_money, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text('السعر المقترح',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, color: Colors.blue, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'اقترح السعر المناسب للخدمة. الصنايعي يمكنه قبول أو رفض أو التفاوض',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: InputDecoration(
                hintText: 'مثال: 50',
                suffixText: 'جنيه',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      BorderSide(color: AppTheme.primaryColor, width: 2),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.isEmpty == true) {
                  return 'من فضلك ادخل السعر المقترح';
                }
                final price = double.tryParse(value!);
                if (price == null || price <= 0) {
                  return 'من فضلك ادخل سعر صحيح';
                }
                if (price < 10) {
                  return 'الحد الأدنى للسعر 10 جنيه';
                }
                if (price > 1000) {
                  return 'الحد الأقصى للسعر 1000 جنيه';
                }
                return null;
              },
            ),
            if (_isEmergency) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.flash_on, color: Colors.orange, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'طلبات الطوارئ قد تحتاج رسوم إضافية حسب الوقت والظروف',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildImageUpload() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.camera_alt, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text('صورة المشكلة (اختياري)',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            if (_problemImage != null) ...[
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: FileImage(_problemImage!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showImageSourceDialog(),
                      icon: const Icon(Icons.edit),
                      label: const Text('تغيير'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _problemImage = null),
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('حذف',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              InkWell(
                onTap: _showImageSourceDialog,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 80,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: Colors.grey.shade300, style: BorderStyle.solid),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade50,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo,
                          size: 24, color: Colors.grey.shade600),
                      const SizedBox(width: 8),
                      const Text('إضافة صورة',
                          style: TextStyle(color: Colors.grey, fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text('تحديد الموقع',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _getCurrentLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text('موقعي الحالي'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _useCurrentLocation
                          ? AppTheme.primaryColor
                          : Colors.grey.shade300,
                      foregroundColor:
                          _useCurrentLocation ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _useCurrentLocation = false);
                      // هنا ممكن نفتح خريطة أو صفحة اختيار العنوان
                    },
                    icon: const Icon(Icons.edit_location),
                    label: const Text('عنوان آخر'),
                  ),
                ),
              ],
            ),
            if (_locationController.text.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _locationController.text,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _isEmergency
              ? [Colors.red.shade600, Colors.red.shade500]
              : [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (_isEmergency ? Colors.red : AppTheme.primaryColor)
                .withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _submitOrder,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isEmergency ? Icons.flash_on : Icons.send,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _isEmergency ? 'إرسال طلب طوارئ' : 'إرسال الطلب',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  // Functions
  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'اختر مصدر الصورة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // خيار الكاميرا
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.camera_alt, color: Colors.blue),
              ),
              title: const Text('التقاط صورة'),
              subtitle: const Text('استخدام الكاميرا'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),

            const SizedBox(height: 8),

            // خيار الاستوديو
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.photo_library, color: Colors.green),
              ),
              title: const Text('من الاستوديو'),
              subtitle: const Text('اختيار صورة موجودة'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),

            const SizedBox(height: 16),

            // زر الإلغاء
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('إلغاء'),
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      setState(() => _problemImage = File(image.path));
    }
  }

  void _getCurrentLocation() async {
    setState(() => _useCurrentLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
          _locationController.text = '📍 موقعك الحالي محفوظ';
        });
      }
    } catch (e) {
      setState(() => _locationController.text = 'مش قادرين نوصل للموقع');
    }
  }

  void _submitOrder() {
    if (_formKey.currentState?.validate() != true) return;
    if (_selectedService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك اختر نوع الخدمة أولاً')),
      );
      return;
    }

    // جلب بيانات المستخدم الحقيقية من AuthCubit
    final authState = context.read<AuthCubit>().state;
    if (!authState.isAuthenticated || authState.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول أولاً')),
      );
      return;
    }

    final currentUser = authState.user!;

    // التحقق من السعر المدخل
    final enteredPrice = double.tryParse(_priceController.text);
    if (enteredPrice == null || enteredPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك ادخل سعر صحيح')),
      );
      return;
    }

    // هنا هنبعت الطلب للـ OrderCubit مع البيانات الحقيقية
    context.read<OrderCubit>().createOrder(
          serviceName: _selectedService!,
          description: _descriptionController.text,
          clientId: currentUser.id, // ✅ المعرف الحقيقي للمستخدم
          clientName: currentUser.name, // ✅ الاسم الحقيقي للمستخدم
          location: _locationController.text.isNotEmpty
              ? _locationController.text
              : 'لم يتم تحديد الموقع',
          price: enteredPrice, // ✅ السعر المقترح من العميل
          latitude: _latitude,
          longitude: _longitude,
        );
  }

  void _showSuccessSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(_isEmergency ? Icons.flash_on : Icons.check_circle,
                color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(_isEmergency
                  ? 'تم إرسال طلب الطوارئ بنجاح! سيتم التواصل معك خلال دقائق'
                  : 'تم إرسال طلبك بنجاح! سيتم التواصل معك قريباً'),
            ),
          ],
        ),
        backgroundColor:
            _isEmergency ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    super.dispose();
  }
}
