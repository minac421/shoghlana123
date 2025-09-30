import 'dart:io';
// 🚨 ملاحظة: هذه الصفحة محفوظة كـ backup
// تم استبدالها بـ UnifiedRegisterPage + Progressive Registration
// لا تحذفها حتى نتأكد من عمل النظام الجديد بشكل صحيح

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/widgets/map_location_picker_osm.dart';
import '../../../../core/widgets/open_street_map_widget.dart';
import '../../../../core/widgets/osm_address_search_widget.dart';
import '../../../../core/services/osm_search_service.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../cubit/document_cubit.dart';
import '../cubit/document_state.dart';
import '../../domain/models/document_model.dart';
import '../../domain/entities/auth_user.dart';
import '../widgets/document_upload_widget.dart';
import '../../../../injection_container.dart' as di;

class CraftsmanRegisterPage extends StatefulWidget {
  const CraftsmanRegisterPage({super.key});

  @override
  State<CraftsmanRegisterPage> createState() => _CraftsmanRegisterPageState();
}

class _CraftsmanRegisterPageState extends State<CraftsmanRegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedCategory;
  String? _selectedProfession;

  final _experienceYearsController = TextEditingController();
  final _dailyRateController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _acceptTerms = false;

  final List<String> _allWorkAreas = [
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'الشرقية',
    'الغربية',
    'المنوفية',
    'القليوبية',
    'البحيرة',
    'كفر الشيخ',
    'دمياط',
    'الدقهلية',
    'بورسعيد',
    'السويس',
    'الإسماعيلية',
    'بني سويف',
    'الفيوم',
    'المنيا',
    'أسيوط',
    'سوهاج',
    'قنا',
    'الأقصر',
    'أسوان',
    'البحر الأحمر',
    'الوادي الجديد',
    'مطروح',
    'شمال سيناء',
    'جنوب سيناء',
  ];

  final List<String> _selectedWorkAreas = [];

  TimeOfDay _workStartTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _workEndTime = const TimeOfDay(hour: 17, minute: 0);

  List<String> _workImages = [];

  final Map<String, List<String>> _governorateAreas = {
    'القاهرة': [
      'المعادي',
      'مدينة نصر',
      'المقطم',
      'حلوان',
      'عين شمس',
      'مصر الجديدة',
      'الزمالك',
      'وسط البلد',
      'المهندسين',
      'العباسية',
      'شبرا',
      'المرج'
    ],
    'الجيزة': [
      'الدقي',
      'المهندسين',
      'فيصل',
      'الهرم',
      '6 أكتوبر',
      'الشيخ زايد',
      'حدائق الأهرام',
      'العجوزة',
      'إمبابة',
      'الوراق'
    ],
    'الإسكندرية': [
      'المنتزه',
      'شرق',
      'وسط',
      'الجمرك',
      'غرب',
      'العجمي',
      'العامرية',
      'برج العرب'
    ],
    'الشرقية': [
      'الزقازيق',
      'منيا القمح',
      'بلبيس',
      'مشتول السوق',
      'أبو حماد',
      'ههيا',
      'الإبراهيمية',
      'ديرب نجم',
      'كفر صقر',
      'أولاد صقر',
      'فاقوس',
      'الحسينية'
    ],
    'القليوبية': [
      'بنها',
      'قليوب',
      'شبرا الخيمة',
      'القناطر الخيرية',
      'الخانكة',
      'كفر شكر',
      'طوخ',
      'شبين القناطر'
    ],
  };

  String? _selectedGovernorate;
  List<String> _availableAreas = [];

  // تنظيم المهن في فئات
  final Map<String, List<String>> _professionCategories = {
    'البناء والتشطيبات': [
      'عامل بناء',
      'نقاش',
      'سباك',
      'كهربائي',
      'دهان',
      'نجار',
      'مبلط',
      'جبسن بورد',
      'عامل رخام',
      'عامل عزل',
    ],
    'الصيانة والإصلاح': [
      'ميكانيكي سيارات',
      'فني تكييف',
      'فني ثلاجات',
      'فني غسالات',
      'فني إلكترونيات',
      'فني أجهزة كهربائية',
      'فني صيانة موبايل',
      'فني صيانة كمبيوتر',
    ],
    'النقل والخدمات': [
      'سائق',
      'عامل نظافة',
      'عامل نقل أثاث',
      'عامل تنظيف خزانات',
      'عامل زراعة',
      'سائق رافعة',
      'سائق معدات ثقيلة',
    ],
    'الخدمات المنزلية': [
      'خياط',
      'طباخ',
      'مربية أطفال',
      'ممرض منزلي',
      'معلم خصوصي',
    ],
    'الحرف والمهارات': [
      'حداد',
      'خراط',
      'نجار موبيليا',
      'صائغ',
      'صانع فخار',
      'حرفي جلد',
      'خطاط',
      'نحات',
    ],
  };

  // قائمة جميع المهن المتاحة
  List<String> _availableProfessions = [];

  // الوصف المختصر وبيانات إضافية
  final _descriptionController = TextEditingController();
  final _certificatesController = TextEditingController();
  bool _canWorkOutsideSelectedAreas = false;
  bool _availableForUrgentJobs = false;

  // مؤشر الخطوة الحالية
  int _currentStep = 0;

  String? _profileImagePath;
  final List<DocumentModel> _userDocuments = [];

  // متغيرات إضافية للخريطة
  late MapController _mapController;
  LatLng _centerLocation = LatLng(30.0444, 31.2357); // موقع افتراضي (القاهرة)
  final List<Marker> _mapMarkers = [];
  String _selectedLocationAddress = '';
  bool _isSearchVisible = false;
  bool _isMapLoading = false;

  @override
  void initState() {
    super.initState();
    // تهيئة قائمة المهن
    _updateAvailableProfessions();

    // تحديث قائمة المناطق عند اختيار محافظة
    if (_selectedGovernorate != null &&
        _governorateAreas.containsKey(_selectedGovernorate)) {
      _availableAreas = _governorateAreas[_selectedGovernorate]!;
    }

    // تهيئة الخريطة
    _mapController = MapController();
    _updateLocationMarker(_centerLocation);
    _getAddressFromLatLng(_centerLocation);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _experienceYearsController.dispose();
    _dailyRateController.dispose();
    _descriptionController.dispose();
    _certificatesController.dispose();
    super.dispose();
  }

  void _register() {
    if (_formKey.currentState?.validate() != true) return;
    if (_selectedProfession == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار المهنة'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (_selectedWorkAreas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار منطقة عمل واحدة على الأقل'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى الموافقة على الشروط والأحكام'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // التحقق من رفع المستندات المطلوبة
    bool hasIdCard = _userDocuments.any((doc) => doc.type == 'id_card');

    if (!hasIdCard) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى رفع صورة بطاقة الهوية الوطنية'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // إنشاء معلومات إضافية للصنايعي
    final workerInfo = {
      'experience_years': _experienceYearsController.text,
      'daily_rate': _dailyRateController.text,
      'work_areas': _selectedWorkAreas,
      'start_time': '${_workStartTime.hour}:${_workStartTime.minute}',
      'end_time': '${_workEndTime.hour}:${_workEndTime.minute}',
      'work_outside_areas': _canWorkOutsideSelectedAreas,
      'available_for_urgent': _availableForUrgentJobs,
      'description': _descriptionController.text,
      'certificates': _certificatesController.text,
      'profile_image': _profileImagePath,
      'documents': _userDocuments.map((doc) => doc.toJson()).toList(),
      'work_images': _workImages,
      'location': {
        'latitude': _centerLocation.latitude,
        'longitude': _centerLocation.longitude,
        'address': _selectedLocationAddress,
      },
    };

    // إرسال البيانات لتسجيل الصنايعي
    final authUser = AuthUser(
      id: '',
      name: _nameController.text,
      phone: _phoneController.text,
      email: '',
      type: 'worker',
      token: '',
      address:
          _selectedWorkAreas.isNotEmpty ? _selectedWorkAreas.join(', ') : '',
      specializations:
          _selectedProfession != null ? [_selectedProfession!] : [],
      additionalInfo: workerInfo,
    );

    context.read<AuthCubit>().register(authUser, _passwordController.text);
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال الاسم';
    }
    if (value.length < 3) {
      return 'يجب أن يكون الاسم 3 أحرف على الأقل';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }
    // رقم هاتف مصري يبدأ بـ 01 ويتكون من 11 رقم
    if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(value)) {
      return 'يرجى إدخال رقم هاتف مصري صحيح';
    }
    return null;
  }

  String? _validateExperienceYears(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال سنوات الخبرة';
    }
    if (int.tryParse(value) == null) {
      return 'يرجى إدخال رقم صحيح';
    }
    return null;
  }

  String? _validateDailyRate(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال سعر اليومية';
    }
    if (double.tryParse(value) == null) {
      return 'يرجى إدخال سعر صحيح';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 8) {
      return 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى تأكيد كلمة المرور';
    }
    if (value != _passwordController.text) {
      return 'كلمة المرور غير متطابقة';
    }
    return null;
  }

  void _selectStartTime() async {
    final TimeOfDay? timeOfDay = await showTimePicker(
      context: context,
      initialTime: _workStartTime,
    );
    if (timeOfDay != null) {
      setState(() {
        _workStartTime = timeOfDay;
      });
    }
  }

  void _selectEndTime() async {
    final TimeOfDay? timeOfDay = await showTimePicker(
      context: context,
      initialTime: _workEndTime,
    );
    if (timeOfDay != null) {
      setState(() {
        _workEndTime = timeOfDay;
      });
    }
  }

  void _toggleWorkArea(String area) {
    setState(() {
      if (_selectedWorkAreas.contains(area)) {
        _selectedWorkAreas.remove(area);
      } else {
        _selectedWorkAreas.add(area);
      }
    });
  }

  void _selectGovernorate(String? governorate) {
    setState(() {
      _selectedGovernorate = governorate;
      _selectedWorkAreas.clear();
      if (governorate != null && _governorateAreas.containsKey(governorate)) {
        _availableAreas = _governorateAreas[governorate]!;
      } else {
        _availableAreas = [];
      }
    });
  }

  // تحديث قائمة المهن المتوفرة بناءً على الفئة المختارة
  void _updateAvailableProfessions() {
    setState(() {
      if (_selectedCategory != null &&
          _professionCategories.containsKey(_selectedCategory)) {
        _availableProfessions = _professionCategories[_selectedCategory]!;
        if (!_availableProfessions.contains(_selectedProfession)) {
          _selectedProfession = null;
        }
      } else {
        _availableProfessions = [];
        _selectedProfession = null;
      }
    });
  }

  // عرض موقع على الخريطة
  void _updateLocationMarker(LatLng location) {
    setState(() {
      _centerLocation = location;
      _mapMarkers.clear();
      _mapMarkers.add(
        createOsmMarker(
          id: 'selectedLocation',
          position: location,
          title: 'الموقع المحدد',
        ),
      );
    });
  }

  // الحصول على العنوان من الإحداثيات
  Future<void> _getAddressFromLatLng(LatLng location) async {
    setState(() {
      _isMapLoading = true;
    });

    try {
      final placemarks =
          await placemarkFromCoordinates(location.latitude, location.longitude);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        List<String> addressParts = [];

        if (place.street != null && place.street!.isNotEmpty) {
          addressParts.add(place.street!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty) {
          addressParts.add(place.administrativeArea!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }

        setState(() {
          _selectedLocationAddress = addressParts.isNotEmpty
              ? addressParts.join(", ")
              : "${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}";

          // أضف المنطقة إلى قائمة مناطق العمل إذا لم تكن موجودة بالفعل
          if (place.administrativeArea != null &&
              place.administrativeArea!.isNotEmpty &&
              !_selectedWorkAreas.contains(place.administrativeArea!)) {
            _selectedWorkAreas.add(place.administrativeArea!);
          }
          if (place.locality != null &&
              place.locality!.isNotEmpty &&
              !_selectedWorkAreas.contains(place.locality!)) {
            _selectedWorkAreas.add(place.locality!);
          }
        });
      } else {
        setState(() {
          _selectedLocationAddress =
              "${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}";
        });
      }
    } catch (e) {
      setState(() {
        _selectedLocationAddress =
            "${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}";
      });
      print("خطأ في الحصول على العنوان: $e");
    } finally {
      setState(() {
        _isMapLoading = false;
      });
    }
  }

  // الحصول على الموقع الحالي
  Future<void> _handleUseCurrentLocation() async {
    try {
      setState(() {
        _isMapLoading = true;
      });

      // التحقق من صلاحيات الموقع
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showError('تم رفض الوصول إلى الموقع');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showError(
            'تم رفض الوصول إلى الموقع بشكل دائم. يرجى تغيير ذلك في إعدادات الجهاز.');
        return;
      }

      // الحصول على الموقع الحالي
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      // تحديث الموقع على الخريطة
      final newLocation = LatLng(position.latitude, position.longitude);
      _updateLocationMarker(newLocation);
      _getAddressFromLatLng(newLocation);
      _mapController.move(newLocation, 15);
    } catch (e) {
      _showError('حدث خطأ أثناء تحديد الموقع: $e');
      print("استثناء في _handleUseCurrentLocation: $e");
    } finally {
      setState(() {
        _isMapLoading = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  // معالجة اختيار نتيجة البحث
  void _handleSearchResultSelected(LocationSearchResult result) {
    final newLocation = LatLng(result.latitude, result.longitude);
    _updateLocationMarker(newLocation);
    _getAddressFromLatLng(newLocation);
    _mapController.move(newLocation, 15);
    setState(() {
      _isSearchVisible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'شغلانة',
          style: TextStyle(
            color: AppTheme.primaryColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, '/login');
            },
            child: Text(
              'تسجيل الدخول',
              style: TextStyle(color: AppTheme.primaryColor),
            ),
          ),
          SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: SizedBox(
              width: 130,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: AppTheme.cardColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                child: const Text('إنشاء حساب'),
              ),
            ),
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // عنوان الصفحة
            Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              child: const Text(
                'تسجيل حساب صنايعي',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // نموذج التسجيل متعدد الخطوات
            Expanded(
              child: BlocProvider<DocumentCubit>(
                create: (context) => di.sl<DocumentCubit>(),
                child: Form(
                  key: _formKey,
                  child: Stepper(
                    type: StepperType.vertical,
                    currentStep: _currentStep,
                    onStepContinue: () {
                      bool isLastStep = _currentStep == 4;
                      if (isLastStep) {
                        _register();
                      } else {
                        setState(() {
                          _currentStep += 1;
                        });
                      }
                    },
                    onStepCancel: () {
                      if (_currentStep > 0) {
                        setState(() {
                          _currentStep -= 1;
                        });
                      }
                    },
                    onStepTapped: (step) {
                      setState(() {
                        _currentStep = step;
                      });
                    },
                    controlsBuilder: (context, controls) {
                      return Container(
                        margin: const EdgeInsets.only(top: 20),
                        child: Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Expanded(
                              flex: 1,
                              child: ElevatedButton(
                                onPressed: controls.onStepContinue,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: Text(
                                  _currentStep == 4 ? 'تسجيل الحساب' : 'التالي',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (_currentStep > 0)
                              Expanded(
                                flex: 1,
                                child: OutlinedButton(
                                  onPressed: controls.onStepCancel,
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                  ),
                                  child: const Text(
                                    'السابق',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                    steps: _buildRegistrationSteps(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Step> _buildRegistrationSteps() {
    return [
      Step(
        title: const Text('المعلومات الشخصية'),
        content: _buildPersonalInfoStep(),
        isActive: _currentStep >= 0,
      ),
      Step(
        title: const Text('المهنة والمهارات'),
        content: _buildProfessionSkillsStep(),
        isActive: _currentStep >= 1,
      ),
      Step(
        title: const Text('مناطق العمل'),
        content: _buildWorkAreasStep(),
        isActive: _currentStep >= 2,
      ),
      Step(
        title: const Text('المستندات'),
        content: _buildDocumentsStep(),
        isActive: _currentStep >= 3,
      ),
      Step(
        title: const Text('المراجعة والتأكيد'),
        content: _buildReviewStep(),
        isActive: _currentStep >= 4,
      ),
    ];
  }

  // بناء خطوة المعلومات الشخصية
  Widget _buildPersonalInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // قسم الصورة الشخصية
        _buildSectionTitle('الصورة الشخصية'),
        const SizedBox(height: 16),

        BlocProvider<DocumentCubit>(
          create: (context) => di.sl<DocumentCubit>(),
          child: DocumentUploadWidget(
            userId: 'temp_user_id', // سيتم تحديثه بعد التسجيل
            documentType: 'profile_picture',
            title: 'الصورة الشخصية',
            description: 'قم برفع صورة شخصية واضحة لك',
            icon: Icons.person,
            onDocumentUploaded: (DocumentModel document) {
              // تخزين مسار الصورة المحددة
              setState(() {
                _profileImagePath = document.filePath;
              });
            },
          ),
        ),

        const SizedBox(height: 32),

        // حقل الاسم الكامل
        _buildFieldLabel('الاسم بالكامل'),
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'مثال: أحمد محمد علي',
            prefixIcon: const Icon(Icons.person),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          validator: _validateName,
        ),
        const SizedBox(height: 16),

        // حقل رقم الهاتف
        _buildFieldLabel('رقم الهاتف'),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: '01xxxxxxxxx',
            prefixIcon: const Icon(Icons.phone),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          validator: _validatePhone,
        ),
        const SizedBox(height: 16),

        // حقل كلمة المرور
        _buildFieldLabel('كلمة المرور'),
        TextFormField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          decoration: InputDecoration(
            hintText: 'كلمة المرور (8 أحرف على الأقل)',
            prefixIcon: const Icon(Icons.lock),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          validator: _validatePassword,
        ),
        const SizedBox(height: 16),

        // حقل تأكيد كلمة المرور
        _buildFieldLabel('تأكيد كلمة المرور'),
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: !_isConfirmPasswordVisible,
          decoration: InputDecoration(
            hintText: 'أعد إدخال كلمة المرور',
            prefixIcon: const Icon(Icons.lock_clock),
            suffixIcon: IconButton(
              icon: Icon(
                _isConfirmPasswordVisible
                    ? Icons.visibility
                    : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                });
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          validator: _validateConfirmPassword,
        ),
      ],
    );
  }

  // بناء خطوة المهنة
  Widget _buildProfessionSkillsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // حقل فئة المهنة
        _buildFieldLabel('فئة المهنة'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              hint: const Text('اختر فئة المهنة'),
              value: _selectedCategory,
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                  _updateAvailableProfessions();
                });
              },
              items: _professionCategories.keys.map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // حقل المهنة التفصيلية
        if (_selectedCategory != null) ...[
          _buildFieldLabel('المهنة'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                hint: const Text('اختر مهنتك'),
                value: _selectedProfession,
                onChanged: (value) {
                  setState(() {
                    _selectedProfession = value;
                  });
                },
                items: _availableProfessions.map((profession) {
                  return DropdownMenuItem<String>(
                    value: profession,
                    child: Text(profession),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // حقل سنوات الخبرة
        _buildFieldLabel('سنوات الخبرة'),
        TextFormField(
          controller: _experienceYearsController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'مثال: 5',
            prefixIcon: const Icon(Icons.work),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          validator: _validateExperienceYears,
        ),
        const SizedBox(height: 16),

        // حقل سعر اليومية
        _buildFieldLabel('سعر اليومية (بالجنيه)'),
        TextFormField(
          controller: _dailyRateController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'مثال: 250',
            prefixIcon: const Icon(Icons.monetization_on),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          validator: _validateDailyRate,
        ),
      ],
    );
  }

  // بناء خطوة مناطق ومواعيد العمل
  Widget _buildWorkAreasStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // عنوان قسم مناطق العمل
        _buildSectionTitle('مناطق العمل'),
        const SizedBox(height: 8),
        const Text(
          'اختر المنطقة التي تعمل فيها عن طريق تحديد موقعك على الخريطة',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),

        // خريطة اختيار الموقع
        Stack(
          children: [
            Container(
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
                child: Stack(
                  children: [
                    // مكون الخريطة
                    OpenStreetMapWidget(
                      center: _centerLocation,
                      markers: _mapMarkers,
                      height: 300,
                      onMapCreated: (controller) {
                        _mapController = controller;
                      },
                      onTap: (position) {
                        _updateLocationMarker(position);
                        _getAddressFromLatLng(position);

                        // إغلاق البحث إذا كان مفتوحًا
                        if (_isSearchVisible) {
                          setState(() {
                            _isSearchVisible = false;
                          });
                        }
                      },
                    ),

                    // مؤشر التحميل
                    if (_isMapLoading)
                      Container(
                        color: Colors.black.withOpacity(0.1),
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),

                    // زر البحث على الخريطة
                    Positioned(
                      top: 10,
                      right: 10,
                      child: FloatingActionButton(
                        mini: true,
                        backgroundColor: Colors.white,
                        onPressed: () {
                          setState(() {
                            _isSearchVisible = !_isSearchVisible;
                          });
                        },
                        child: Icon(
                          _isSearchVisible ? Icons.close : Icons.search,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),

                    // زر العودة للمركز
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: FloatingActionButton(
                        mini: true,
                        backgroundColor: Colors.white,
                        onPressed: () {
                          _mapController.move(_centerLocation, 15);
                        },
                        child: const Icon(Icons.center_focus_strong,
                            color: AppTheme.primaryColor),
                      ),
                    ),

                    // زر الموقع الحالي
                    Positioned(
                      bottom: 10,
                      left: 10,
                      child: FloatingActionButton(
                        mini: true,
                        backgroundColor: Colors.white,
                        onPressed: _handleUseCurrentLocation,
                        child: const Icon(Icons.my_location,
                            color: AppTheme.primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // منطقة البحث إذا كانت مرئية
            if (_isSearchVisible)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.borderRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: OsmAddressSearchWidget(
                    onLocationSelected: _handleSearchResultSelected,
                    useMockService: false,
                  ),
                ),
              ),
          ],
        ),

        // عرض عنوان الموقع المختار
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _selectedLocationAddress.isNotEmpty
                      ? _selectedLocationAddress
                      : 'لم يتم تحديد موقع',
                  style: const TextStyle(
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // عرض المناطق المختارة
        _buildFieldLabel('المناطق المختارة'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: _selectedWorkAreas.isEmpty
              ? const Text('لم يتم اختيار مناطق بعد',
                  style: TextStyle(color: Colors.grey))
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _selectedWorkAreas.map((area) {
                    return Chip(
                      label: Text(area),
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.05),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        setState(() {
                          _selectedWorkAreas.remove(area);
                        });
                      },
                    );
                  }).toList(),
                ),
        ),
        const SizedBox(height: 16),

        // إدخال منطقة عمل يدوياً
        TextFormField(
          decoration: InputDecoration(
            labelText: 'إضافة منطقة عمل يدوياً',
            hintText: 'اكتب اسم المنطقة ثم اضغط على إضافة',
            suffixIcon: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                final controller = TextEditingController();
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('إضافة منطقة عمل'),
                    content: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'اكتب اسم المنطقة',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('إلغاء'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          final area = controller.text.trim();
                          if (area.isNotEmpty &&
                              !_selectedWorkAreas.contains(area)) {
                            setState(() {
                              _selectedWorkAreas.add(area);
                            });
                          }
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                        ),
                        child: const Text('إضافة'),
                      ),
                    ],
                  ),
                );
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // قسم ساعات العمل
        _buildSectionTitle('ساعات العمل'),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('من'),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _selectStartTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius:
                            BorderRadius.circular(AppDimensions.borderRadius),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.access_time, size: 18),
                          const SizedBox(width: 8),
                          Text('${_workStartTime.format(context)}'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('إلى'),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _selectEndTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius:
                            BorderRadius.circular(AppDimensions.borderRadius),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.access_time, size: 18),
                          const SizedBox(width: 8),
                          Text('${_workEndTime.format(context)}'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // خيارات عمل إضافية
        SwitchListTile(
          title: const Text('متاح للعمل خارج المناطق المحددة بسعر إضافي'),
          value: _canWorkOutsideSelectedAreas,
          onChanged: (value) {
            setState(() {
              _canWorkOutsideSelectedAreas = value;
            });
          },
          activeColor: AppTheme.primaryColor,
          contentPadding: EdgeInsets.zero,
        ),

        SwitchListTile(
          title: const Text('متاح للطلبات العاجلة'),
          value: _availableForUrgentJobs,
          onChanged: (value) {
            setState(() {
              _availableForUrgentJobs = value;
            });
          },
          activeColor: AppTheme.primaryColor,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  // بناء خطوة المستندات والشهادات
  Widget _buildDocumentsStep() {
    return BlocProvider<DocumentCubit>(
      create: (context) => di.sl<DocumentCubit>(),
      child: Builder(
        builder: (context) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                'رفع المستندات الشخصية والمهنية',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'المستندات المطلوبة للتحقق من هويتك وخبرتك في المجال. الصورة الشخصية وبطاقة الهوية مطلوبة لجميع المهنيين.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMedium,
                ),
              ),

              const SizedBox(height: 24),

              // صورة شخصية (إلزامية)
              DocumentUploadWidget(
                userId:
                    'temp_user_id', // سيتم استبداله بمعرف المستخدم الفعلي بعد التسجيل
                documentType: 'profile_picture',
                title: 'الصورة الشخصية',
                description: 'قم برفع صورة شخصية واضحة بخلفية بيضاء',
                icon: Icons.person,
                isRequired: true,
                onDocumentUploaded: (document) {
                  setState(() {
                    _profileImagePath = document.filePath;

                    // تحديث أو إضافة المستند في القائمة
                    final existingIndex = _userDocuments
                        .indexWhere((doc) => doc.type == 'profile_picture');

                    if (existingIndex >= 0) {
                      _userDocuments[existingIndex] = document;
                    } else {
                      _userDocuments.add(document);
                    }
                  });
                },
              ),

              // بطاقة الهوية (إلزامية)
              DocumentUploadWidget(
                userId: 'temp_user_id',
                documentType: 'id_card',
                title: 'بطاقة الهوية',
                description:
                    'قم برفع صورة واضحة لبطاقة الهوية من الأمام والخلف',
                icon: Icons.credit_card,
                isRequired: true,
                onDocumentUploaded: (document) {
                  setState(() {
                    final existingIndex = _userDocuments
                        .indexWhere((doc) => doc.type == 'id_card');

                    if (existingIndex >= 0) {
                      _userDocuments[existingIndex] = document;
                    } else {
                      _userDocuments.add(document);
                    }
                  });
                },
              ),

              // شهادات أو مؤهلات (اختيارية)
              DocumentUploadWidget(
                userId: 'temp_user_id',
                documentType: 'certificate',
                title: 'شهادات أو مؤهلات',
                description:
                    'قم برفع صور للشهادات أو المؤهلات التي تملكها (اختياري)',
                icon: Icons.school,
                onDocumentUploaded: (document) {
                  setState(() {
                    final existingIndex = _userDocuments
                        .indexWhere((doc) => doc.type == 'certificate');

                    if (existingIndex >= 0) {
                      _userDocuments[existingIndex] = document;
                    } else {
                      _userDocuments.add(document);
                    }
                  });
                },
              ),

              // تصريح عمل (اختياري)
              DocumentUploadWidget(
                userId: 'temp_user_id',
                documentType: 'work_permit',
                title: 'تصريح عمل',
                description:
                    'قم برفع صورة لتصريح العمل إذا كان متوفراً (اختياري)',
                icon: Icons.work,
                onDocumentUploaded: (document) {
                  setState(() {
                    final existingIndex = _userDocuments
                        .indexWhere((doc) => doc.type == 'work_permit');

                    if (existingIndex >= 0) {
                      _userDocuments[existingIndex] = document;
                    } else {
                      _userDocuments.add(document);
                    }
                  });
                },
              ),

              // نماذج أعمال سابقة (اختيارية)
              DocumentUploadWidget(
                userId: 'temp_user_id',
                documentType: 'work_sample',
                title: 'نماذج أعمال سابقة',
                description: 'قم برفع صور لنماذج من أعمالك السابقة (اختياري)',
                icon: Icons.home_repair_service,
                onDocumentUploaded: (document) {
                  setState(() {
                    final existingIndex = _userDocuments
                        .indexWhere((doc) => doc.type == 'work_sample');

                    if (existingIndex >= 0) {
                      _userDocuments[existingIndex] = document;
                    } else {
                      _userDocuments.add(document);
                    }
                  });
                },
              ),

              const SizedBox(height: 16),

              // ملاحظة حول المستندات
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.borderRadius),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber.shade800),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ملاحظة هامة',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.amber.shade900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'سيتم التحقق من المستندات من قبل فريق شغلانة قبل تفعيل حسابك. يرجى التأكد من رفع مستندات واضحة وسارية.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.amber.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // بناء خطوة المراجعة النهائية
  Widget _buildReviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'مراجعة المعلومات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'يرجى مراجعة جميع المعلومات قبل تقديم طلب التسجيل',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textMedium,
          ),
        ),

        const SizedBox(height: 24),

        // معلومات شخصية
        _buildReviewSection(
          title: 'المعلومات الشخصية',
          icon: Icons.person,
          items: [
            {'الاسم الكامل': _nameController.text},
            {'رقم الهاتف': _phoneController.text},
          ],
        ),

        const SizedBox(height: 16),

        // معلومات المهنة
        _buildReviewSection(
          title: 'المهنة والمهارات',
          icon: Icons.work,
          items: [
            {'المهنة': _selectedProfession ?? '-'},
            {'سنوات الخبرة': _experienceYearsController.text},
            {'السعر اليومي': '${_dailyRateController.text} جنيه/يوم'},
          ],
        ),

        const SizedBox(height: 16),

        // مناطق العمل
        _buildReviewSection(
          title: 'مناطق العمل',
          icon: Icons.location_on,
          items: [
            {
              'المناطق': _selectedWorkAreas.isEmpty
                  ? 'لم يتم اختيار مناطق'
                  : _selectedWorkAreas.join(', ')
            },
            {
              'ساعات العمل':
                  'من ${_workStartTime.format(context)} إلى ${_workEndTime.format(context)}'
            },
            {
              'العمل خارج المناطق المحددة':
                  _canWorkOutsideSelectedAreas ? 'نعم' : 'لا'
            },
            {'متاح للحالات العاجلة': _availableForUrgentJobs ? 'نعم' : 'لا'},
          ],
        ),

        const SizedBox(height: 16),

        // المستندات المرفوعة
        _buildReviewSection(
          title: 'المستندات المرفوعة',
          icon: Icons.description,
          items: _userDocuments.isEmpty
              ? [
                  {'المستندات': 'لم يتم رفع مستندات'}
                ]
              : _userDocuments
                  .map((doc) => {_getDocumentTypeName(doc.type): 'تم الرفع'})
                  .toList(),
        ),

        const SizedBox(height: 16),

        // وصف مختصر
        if (_descriptionController.text.isNotEmpty)
          _buildReviewSection(
            title: 'وصف مختصر',
            icon: Icons.description,
            items: [
              {'الوصف': _descriptionController.text},
            ],
          ),

        const SizedBox(height: 32),

        // الموافقة على الشروط والأحكام
        Row(
          children: [
            Checkbox(
              value: _acceptTerms,
              onChanged: (value) {
                setState(() {
                  _acceptTerms = value ?? false;
                });
              },
              activeColor: AppTheme.primaryColor,
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _acceptTerms = !_acceptTerms;
                  });
                },
                child: RichText(
                  text: TextSpan(
                    text: 'أوافق على ',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textDark,
                    ),
                    children: [
                      TextSpan(
                        text: 'الشروط والأحكام',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const TextSpan(
                        text: ' وأتعهد بأن جميع البيانات المذكورة صحيحة.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // ملاحظة حول المراجعة
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.green.shade800),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'سيتم مراجعة طلبك من قبل فريق شغلانة خلال 24-48 ساعة وإخطارك بالنتيجة عبر رسالة نصية أو إشعار على التطبيق.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.green.shade900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // بناء قسم من مراجعة المعلومات
  Widget _buildReviewSection({
    required String title,
    required IconData icon,
    required List<Map<String, String>> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) {
            final entry = item.entries.first;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 100,
                    child: Text(
                      '${entry.key}:',
                      style: TextStyle(
                        color: AppTheme.textMedium,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // الحصول على اسم نوع المستند بالعربية
  String _getDocumentTypeName(String docType) {
    switch (docType) {
      case 'profile_picture':
        return 'الصورة الشخصية';
      case 'id_card':
        return 'بطاقة الهوية';
      case 'certificate':
        return 'الشهادات والمؤهلات';
      case 'work_permit':
        return 'تصريح العمل';
      case 'work_sample':
        return 'نماذج أعمال سابقة';
      default:
        return 'مستند';
    }
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
    );
  }
}
