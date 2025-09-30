import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_text_field.dart';
import '../../../../core/animations/fade_slide_animation.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../domain/entities/auth_user.dart';

class UnifiedRegisterPage extends StatefulWidget {
  const UnifiedRegisterPage({super.key});

  @override
  State<UnifiedRegisterPage> createState() => _UnifiedRegisterPageState();
}

class _UnifiedRegisterPageState extends State<UnifiedRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedUserType = 'client'; // افتراضي عميل
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() {
    if (_formKey.currentState?.validate() != true) return;

    final user = AuthUser(
      id: '',
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      type: _selectedUserType,
      token: '',
    );

    context.read<AuthCubit>().register(user, _passwordController.text);
  }

  void _loginWithGoogle() {
    context.read<AuthCubit>().loginWithGoogle();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال الاسم';
    }
    if (value.trim().length < 3) {
      return 'يجب أن يكون الاسم 3 أحرف على الأقل';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
      return 'يرجى إدخال بريد إلكتروني صحيح';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }
    if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(value.trim())) {
      return 'يرجى إدخال رقم هاتف مصري صحيح';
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
      appBar: AppBar(
        title: const Text('إنشاء حساب جديد'),
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        centerTitle: true,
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
                content: Text('تم إنشاء الحساب بنجاح! 🎉'),
                backgroundColor: AppTheme.successColor,
                behavior: SnackBarBehavior.floating,
              ),
            );

            // توجيه حسب نوع المستخدم
            if (state.user?.type == 'worker') {
              Navigator.pushReplacementNamed(context, '/worker');
            } else {
              Navigator.pushReplacementNamed(context, '/home');
            }
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // عنوان الصفحة
                  FadeSlideAnimation(
                    child: Column(
                      children: [
                        Icon(
                          Icons.person_add,
                          size: 60,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'مرحباً بك في شغلانة',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'تسجيل سريع في 30 ثانية',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.textMedium,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    index: 0,
                  ),

                  const SizedBox(height: 32),

                  // الاسم
                  FadeSlideAnimation(
                    child: UnifiedTextField(
                      label: 'الاسم الكامل',
                      controller: _nameController,
                      hint: 'مثال: أحمد محمد علي',
                      prefixIcon: const Icon(Icons.person),
                      validator: _validateName,
                      keyboardType: TextInputType.name,
                    ),
                    index: 1,
                  ),

                  const SizedBox(height: 16),

                  // البريد الإلكتروني
                  FadeSlideAnimation(
                    child: UnifiedTextField(
                      label: 'البريد الإلكتروني',
                      controller: _emailController,
                      hint: 'example@gmail.com',
                      prefixIcon: const Icon(Icons.email),
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    index: 2,
                  ),

                  const SizedBox(height: 16),

                  // رقم الهاتف
                  FadeSlideAnimation(
                    child: UnifiedTextField(
                      label: 'رقم الهاتف',
                      controller: _phoneController,
                      hint: '01234567890',
                      prefixIcon: const Icon(Icons.phone),
                      validator: _validatePhone,
                      keyboardType: TextInputType.phone,
                    ),
                    index: 3,
                  ),

                  const SizedBox(height: 16),

                  // كلمة المرور
                  FadeSlideAnimation(
                    child: UnifiedTextField(
                      label: 'كلمة المرور',
                      controller: _passwordController,
                      hint: 'على الأقل 6 أحرف',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                      obscureText: !_isPasswordVisible,
                      validator: _validatePassword,
                    ),
                    index: 4,
                  ),

                  const SizedBox(height: 24),

                  // اختيار نوع المستخدم
                  FadeSlideAnimation(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.primaryColor.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'اختر نوع حسابك:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // خيار العميل
                          GestureDetector(
                            onTap: () =>
                                setState(() => _selectedUserType = 'client'),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _selectedUserType == 'client'
                                    ? AppTheme.primaryColor.withOpacity(0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _selectedUserType == 'client'
                                      ? AppTheme.primaryColor
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Radio<String>(
                                    value: 'client',
                                    groupValue: _selectedUserType,
                                    onChanged: (value) => setState(
                                        () => _selectedUserType = value!),
                                    activeColor: AppTheme.primaryColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.person,
                                    color: _selectedUserType == 'client'
                                        ? AppTheme.primaryColor
                                        : AppTheme.textMedium,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'عميل',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: _selectedUserType == 'client'
                                                ? AppTheme.primaryColor
                                                : AppTheme.textDark,
                                          ),
                                        ),
                                        Text(
                                          'أحتاج خدمات الصنايعية والحرفيين',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // خيار الصنايعي
                          GestureDetector(
                            onTap: () =>
                                setState(() => _selectedUserType = 'worker'),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _selectedUserType == 'worker'
                                    ? AppTheme.primaryColor.withOpacity(0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _selectedUserType == 'worker'
                                      ? AppTheme.primaryColor
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Radio<String>(
                                    value: 'worker',
                                    groupValue: _selectedUserType,
                                    onChanged: (value) => setState(
                                        () => _selectedUserType = value!),
                                    activeColor: AppTheme.primaryColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.engineering,
                                    color: _selectedUserType == 'worker'
                                        ? AppTheme.primaryColor
                                        : AppTheme.textMedium,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'صنايعي',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: _selectedUserType == 'worker'
                                                ? AppTheme.primaryColor
                                                : AppTheme.textDark,
                                          ),
                                        ),
                                        Text(
                                          'أقدم خدمات مهنية وحرفية للعملاء',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    index: 5,
                  ),

                  const SizedBox(height: 32),

                  // زر إنشاء الحساب
                  FadeSlideAnimation(
                    child: BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        return UnifiedButton(
                          text: 'إنشاء حساب',
                          onPressed: _register,
                          isLoading: state.isLoading,
                          type: ButtonType.primary,
                          size: ButtonSize.large,
                          icon: Icons.person_add,
                        );
                      },
                    ),
                    index: 6,
                  ),

                  const SizedBox(height: 20),

                  // فاصل "أو"
                  FadeSlideAnimation(
                    child: Row(
                      children: [
                        Expanded(
                          child:
                              Divider(color: AppTheme.textLight, thickness: 1),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'أو',
                            style: TextStyle(
                              color: AppTheme.textMedium,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Expanded(
                          child:
                              Divider(color: AppTheme.textLight, thickness: 1),
                        ),
                      ],
                    ),
                    index: 7,
                  ),

                  const SizedBox(height: 20),

                  // زر Google
                  FadeSlideAnimation(
                    child: BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        return UnifiedButton(
                          text: 'تسجيل بـ Google',
                          onPressed: _loginWithGoogle,
                          isLoading: state.isLoading,
                          type: ButtonType.outlined,
                          size: ButtonSize.large,
                          icon: Icons.g_translate,
                        );
                      },
                    ),
                    index: 8,
                  ),

                  const SizedBox(height: 24),

                  // رابط تسجيل الدخول
                  FadeSlideAnimation(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'لديك حساب بالفعل؟',
                          style: TextStyle(
                            color: AppTheme.textDark,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(context, '/login');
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
                    index: 9,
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
