// 🚨 ملاحظة: هذه الصفحة محفوظة كـ backup
// تم استبدالها بـ UnifiedRegisterPage
// لا تحذفها حتى نتأكد من عمل الصفحة الجديدة بشكل صحيح

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_text_field.dart';
import '../../../../core/widgets/map_location_picker_osm.dart';
import '../../domain/models/user_model.dart';
import '../../domain/entities/auth_user.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class ClientRegisterPage extends StatefulWidget {
  const ClientRegisterPage({super.key});

  @override
  State<ClientRegisterPage> createState() => _ClientRegisterPageState();
}

class _ClientRegisterPageState extends State<ClientRegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  String? _selectedGovernorate;
  double? _latitude;
  double? _longitude;
  String? _selectedAddress;

  // قائمة المحافظات المصرية
  final List<String> _governorates = const [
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

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // فتح محدد الموقع
  void _openLocationPicker() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapLocationPickerOSM(
          initialLatitude: _latitude,
          initialLongitude: _longitude,
          onLocationSelected: (latitude, longitude, address) {
            setState(() {
              _latitude = latitude;
              _longitude = longitude;
              _addressController.text = address;
              _selectedAddress = address;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم تحديد الموقع بنجاح'),
                backgroundColor: AppTheme.successColor,
                duration: Duration(seconds: 2),
              ),
            );
          },
        ),
      ),
    );
  }

  void _register() {
    if (_formKey.currentState?.validate() != true) return;
    if (_selectedGovernorate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار المحافظة'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // إضافة المحافظة إلى العنوان
    final address = _selectedAddress != null
        ? '${_selectedAddress}, ${_selectedGovernorate}'
        : '${_addressController.text}, ${_selectedGovernorate}';

    // إرسال البيانات لتسجيل العميل
    final authUser = AuthUser(
      id: '',
      name: _nameController.text,
      phone: _phoneController.text,
      email: '',
      type: 'client',
      token: '',
      address: address,
      additionalInfo: _latitude != null && _longitude != null
          ? {
              'latitude': _latitude,
              'longitude': _longitude,
            }
          : null,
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
    // رقم هاتف مصري
    if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(value)) {
      return 'يرجى إدخال رقم هاتف مصري صحيح';
    }
    return null;
  }

  String? _validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال العنوان';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 6) {
      return 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const WhiteAppBar(
        title: 'تسجيل كعميل',
      ),
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'حدث خطأ'),
                backgroundColor: AppTheme.errorColor,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state.status == AuthStatus.authenticated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم إنشاء الحساب بنجاح'),
                backgroundColor: AppTheme.successColor,
                behavior: SnackBarBehavior.floating,
              ),
            );

            Navigator.pushReplacementNamed(context, '/home');
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // الصورة الشخصية
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              // التقاط صورة
                            },
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.camera_alt,
                                  color: AppTheme.primaryColor,
                                  size: 40,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'اضف صورة شخصية',
                            style: TextStyle(
                              color: AppTheme.primaryColor,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // الاسم بالكامل
                    UnifiedTextField(
                      label: 'الاسم بالكامل',
                      controller: _nameController,
                      hint: 'ادخل اسمك الكامل',
                      prefixIcon: const Icon(Icons.person),
                      validator: _validateName,
                    ),
                    const SizedBox(height: 16),

                    // رقم الهاتف
                    UnifiedTextField(
                      label: 'رقم الهاتف',
                      controller: _phoneController,
                      hint: '01xxxxxxxxx',
                      keyboardType: TextInputType.phone,
                      prefixIcon: const Icon(Icons.phone),
                      validator: _validatePhone,
                    ),
                    const SizedBox(height: 16),

                    // المحافظة
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'المحافظة',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: ButtonTheme(
                              alignedDropdown: true,
                              child: DropdownButtonFormField<String>(
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                  border: InputBorder.none,
                                ),
                                hint: Text(
                                  'اختر المحافظة',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(color: AppTheme.textLight),
                                ),
                                icon: Icon(Icons.keyboard_arrow_down,
                                    color: AppTheme.textMedium),
                                isExpanded: true,
                                isDense: true,
                                value: _selectedGovernorate,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedGovernorate = value;
                                  });
                                },
                                items: _governorates.map((governorate) {
                                  return DropdownMenuItem<String>(
                                    value: governorate,
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      governorate,
                                      textAlign: TextAlign.right,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                alignment: Alignment.centerRight,
                                dropdownColor: AppTheme.backgroundColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // العنوان
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'العنوان',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Stack(
                          children: [
                            TextFormField(
                              controller: _addressController,
                              decoration: InputDecoration(
                                hintText: 'ادخل عنوانك بالتفصيل',
                                prefixIcon: const Icon(Icons.location_on),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                suffixIcon: IconButton(
                                  icon: const Icon(
                                    Icons.map,
                                    color: AppTheme.primaryColor,
                                  ),
                                  onPressed: _openLocationPicker,
                                  tooltip: 'تحديد الموقع على الخريطة',
                                ),
                              ),
                              validator: _validateAddress,
                              maxLines: 2,
                              readOnly: true,
                              onTap: _openLocationPicker,
                            ),
                            if (_latitude != null && _longitude != null)
                              Positioned(
                                top: 8,
                                left: 48,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.successColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: AppTheme.successColor,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'تم تحديد الموقع',
                                        style: TextStyle(
                                          color: AppTheme.successColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'انقر على أيقونة الخريطة لتحديد موقعك بدقة',
                          style: TextStyle(
                            color: AppTheme.textMedium,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // كلمة المرور
                    PasswordTextField(
                      label: 'كلمة المرور',
                      controller: _passwordController,
                      hint: 'ادخل كلمة المرور',
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 32),

                    // زر تسجيل الحساب
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        return SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: state.isLoading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              disabledBackgroundColor:
                                  AppTheme.primaryColor.withOpacity(0.5),
                              foregroundColor: AppTheme.textLight,
                              elevation: 2,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: state.isLoading
                                ? SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: AppTheme.textLight,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'تسجيل الحساب',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // رابط تسجيل الدخول
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'لديك حساب بالفعل؟',
                            style: TextStyle(
                              color: AppTheme.textDark,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/login');
                            },
                            child: Text(
                              'تسجيل الدخول',
                              style: TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // حقوق الملكية
                    Center(
                      child: Text(
                        'جميع الحقوق محفوظة © 2024 شغلانة',
                        style: TextStyle(
                          color: AppTheme.textLight,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
