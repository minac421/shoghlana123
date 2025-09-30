import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_text_field.dart';
import '../../domain/entities/auth_user.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class CompleteProfileScreen extends StatefulWidget {
  static const String routeName = '/complete-profile';

  const CompleteProfileScreen({Key? key}) : super(key: key);

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _phoneController = TextEditingController();

  String _selectedUserType = 'client';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // الحصول على البيانات المرسلة من الصفحة السابقة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        if (args['phone'] != null) {
          _phoneController.text = args['phone'];
        }
        if (args['userType'] != null) {
          setState(() {
            _selectedUserType = args['userType'];
          });
        }
      }
    });
  }

  void _completeProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // الحصول على المستخدم الحالي من AuthCubit
      final authCubit = BlocProvider.of<AuthCubit>(context);
      final currentUser = authCubit.state.user;

      if (currentUser != null) {
        // تحديث بيانات المستخدم
        final updatedUser = AuthUser(
          id: currentUser.id,
          name: currentUser.name,
          email: currentUser.email,
          phone: _phoneController.text,
          type: _selectedUserType,
          token: currentUser.token,
          profileImage: currentUser.profileImage,
        );

        // حفظ البيانات المحدثة (هنا يجب استدعاء API لتحديث البيانات في Supabase)
        await _updateUserProfile(updatedUser);

        // التوجيه للصفحة المناسبة
        if (_selectedUserType == 'worker') {
          Navigator.pushReplacementNamed(context, '/worker');
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        setState(() {
          _errorMessage = 'خطأ في الحصول على بيانات المستخدم';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ في حفظ البيانات: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateUserProfile(AuthUser user) async {
    // TODO: استدعاء API لتحديث البيانات في Supabase
    // await authRepository.updateUserProfile(user);

    // محاكاة تحديث البيانات
    await Future.delayed(const Duration(seconds: 1));
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }
    if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(value)) {
      return 'يرجى إدخال رقم هاتف مصري صحيح';
    }
    return null;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const WhiteAppBar(
        title: 'إكمال البيانات',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // شعار التطبيق
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_add,
                      size: 40,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // العنوان
                Center(
                  child: Text(
                    'إكمال البيانات',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'يرجى إضافة البيانات الناقصة لإكمال حسابك',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textMedium,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 32),

                // حقل رقم الهاتف
                UnifiedTextField(
                  label: 'رقم الهاتف',
                  controller: _phoneController,
                  hint: '01xxxxxxxxx',
                  prefixIcon: const Icon(Icons.phone),
                  validator: _validatePhone,
                  keyboardType: TextInputType.phone,
                  enabled: !_isLoading,
                ),
                const SizedBox(height: 24),

                // اختيار نوع المستخدم
                Text(
                  'نوع الحساب',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 12),

                // خيارات نوع المستخدم
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (!_isLoading) {
                            setState(() {
                              _selectedUserType = 'client';
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _selectedUserType == 'client'
                                ? AppTheme.primaryColor.withOpacity(0.1)
                                : AppTheme.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedUserType == 'client'
                                  ? AppTheme.primaryColor
                                  : AppTheme.dividerColor,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.person,
                                size: 32,
                                color: _selectedUserType == 'client'
                                    ? AppTheme.primaryColor
                                    : AppTheme.textMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'عميل',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedUserType == 'client'
                                      ? AppTheme.primaryColor
                                      : AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'أحتاج خدمات صيانة',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMedium,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (!_isLoading) {
                            setState(() {
                              _selectedUserType = 'worker';
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _selectedUserType == 'worker'
                                ? AppTheme.primaryColor.withOpacity(0.1)
                                : AppTheme.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedUserType == 'worker'
                                  ? AppTheme.primaryColor
                                  : AppTheme.dividerColor,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.construction,
                                size: 32,
                                color: _selectedUserType == 'worker'
                                    ? AppTheme.primaryColor
                                    : AppTheme.textMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'صنايعي',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedUserType == 'worker'
                                      ? AppTheme.primaryColor
                                      : AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'أقدم خدمات صيانة',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMedium,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // رسالة الخطأ
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: AppTheme.errorColor,
                        fontSize: 14,
                      ),
                    ),
                  ),
                if (_errorMessage != null) const SizedBox(height: 16),

                // زر إكمال البيانات
                UnifiedButton(
                  text: 'إكمال البيانات',
                  onPressed: _completeProfile,
                  isLoading: _isLoading,
                  type: ButtonType.primary,
                  size: ButtonSize.large,
                ),

                const SizedBox(height: 24),

                // ملاحظة
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'يمكنك تغيير نوع حسابك لاحقاً من خلال الإعدادات.',
                          style: TextStyle(
                            color: AppTheme.textDark,
                            fontSize: 14,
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
    );
  }
}
