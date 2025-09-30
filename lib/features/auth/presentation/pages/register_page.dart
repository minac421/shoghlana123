// 🚨 ملاحظة: هذه الصفحة محفوظة كـ backup
// تم استبدالها بـ UnifiedRegisterPage
// لا تحذفها حتى نتأكد من عمل الصفحة الجديدة بشكل صحيح

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_text_field.dart';
import '../../domain/models/user_model.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'login_page.dart';
import '../../domain/entities/auth_user.dart';

class RegisterPage extends StatefulWidget {
  static const String routeName = '/register';
  final String userType;

  const RegisterPage({Key? key, required this.userType}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _acceptTerms = false;
  bool _isLoading = false;
  String? _errorMessage;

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
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب الموافقة على الشروط والأحكام'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final user = AuthUser(
      id: '',
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      type: widget.userType,
      token: '',
    );

    final authCubit = BlocProvider.of<AuthCubit>(context);

    authCubit.register(user, _passwordController.text);

    authCubit.stream.listen((state) {
      if (state is AuthError) {
        setState(() {
          _isLoading = false;
          _errorMessage = state.message;
        });
      } else if (state is Authenticated) {
        setState(() {
          _isLoading = false;
        });

        Navigator.pushReplacementNamed(context, '/home');
      }
    });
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

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return null; // البريد الإلكتروني اختياري
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'يرجى إدخال بريد إلكتروني صحيح';
    }
    return null;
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

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 8) {
      return 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';
    }
    return null;
  }

  String _getUserTypeTitle() {
    return widget.userType == 'worker' ? 'صنايعي' : 'عميل';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const WhiteAppBar(
        title: 'إنشاء حساب',
      ),
      body: SafeArea(
        child: BlocListener<AuthCubit, AuthState>(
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

              // توجيه المستخدم حسب نوع الحساب
              if (state.user?.type == 'worker') {
                Navigator.pushReplacementNamed(context, '/worker');
              } else {
                Navigator.pushReplacementNamed(context, '/home');
              }
            }
          },
          child: Center(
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
                        child: Center(
                          child: Icon(
                            Icons.business_center,
                            size: 40,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // عنوان الصفحة
                    Center(
                      child: Text(
                        'إنشاء حساب جديد - ${_getUserTypeTitle()}',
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
                        'أدخل بياناتك للتسجيل في المنصة',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.textMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // حقل الاسم
                    UnifiedTextField(
                      label: 'الاسم الكامل',
                      controller: _nameController,
                      hint: 'أدخل اسمك الكامل',
                      prefixIcon: const Icon(Icons.person),
                      validator: _validateName,
                      keyboardType: TextInputType.name,
                    ),
                    const SizedBox(height: 16),

                    // حقل البريد الإلكتروني (اختياري)
                    UnifiedTextField(
                      label: 'البريد الإلكتروني (اختياري)',
                      controller: _emailController,
                      hint: 'أدخل بريدك الإلكتروني',
                      prefixIcon: const Icon(Icons.email),
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),

                    // حقل رقم الهاتف
                    UnifiedTextField(
                      label: 'رقم الهاتف',
                      controller: _phoneController,
                      hint: '01xxxxxxxxx',
                      prefixIcon: const Icon(Icons.phone),
                      validator: _validatePhone,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),

                    // حقل كلمة المرور
                    PasswordTextField(
                      label: 'كلمة المرور',
                      controller: _passwordController,
                      hint: 'أدخل كلمة المرور',
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 24),

                    // الموافقة على الشروط والأحكام
                    Row(
                      children: [
                        Checkbox(
                          value: _acceptTerms,
                          activeColor: AppTheme.primaryColor,
                          onChanged: (value) {
                            setState(() {
                              _acceptTerms = value ?? false;
                            });
                          },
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
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textDark,
                                ),
                                children: [
                                  const TextSpan(text: 'أوافق على '),
                                  TextSpan(
                                    text: 'الشروط والأحكام',
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const TextSpan(text: ' الخاصة بالتطبيق'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // زر إنشاء الحساب
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        return UnifiedButton(
                          text: 'إنشاء حساب',
                          onPressed: _register,
                          isLoading: state.isLoading,
                          type: ButtonType.primary,
                          size: ButtonSize.large,
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // لديك حساب بالفعل؟
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'لديك حساب بالفعل؟',
                            style: TextStyle(
                              color: AppTheme.textDark,
                            ),
                          ),
                          UnifiedButton(
                            text: 'تسجيل الدخول',
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const LoginPage()),
                              );
                            },
                            type: ButtonType.text,
                            size: ButtonSize.small,
                            fullWidth: false,
                          ),
                        ],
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
